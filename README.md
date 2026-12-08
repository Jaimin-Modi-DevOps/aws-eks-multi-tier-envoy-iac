# aws-eks-multi-tier-envoy-iac
# AWS EKS & Envoy Gateway Infrastructure Platform (Terraform + Ansible)

A production-grade, multi-tier AWS and Amazon EKS reference architecture modeled after enterprise cloud environments—scaled for personal projects and lab budgets.

* **Terraform** provisions all stateful cloud infrastructure: dedicated VPC, public/private subnet tiers, Security Groups, NACLs, hardened jumpbox host, Amazon EKS cluster with isolated `production` and `staging` node groups, private RDS PostgreSQL, Route 53 DNS, and ACM TLS certificates.
* **Ansible** handles OS-level jumpbox hardening and bootstraps in-cluster Kubernetes controllers: Kubernetes Gateway API CRDs, Envoy Gateway (with automatic HTTP-to-HTTPS redirect), ExternalDNS via EKS Pod Identity, network policies, and Grafana Alloy observability.

---

## Architecture Diagram

mermaid
flowchart TB
    Internet(["Internet Clients & Scanners<br/>HTTP :80 | HTTPS :443"])
    Admin(["Admin Workstation<br/>Restricted CIDR /32"])

    subgraph AWS["AWS Account (us-east-2)"]
        R53["Route 53 Hosted Zone<br/>*.yourdomain.com"]
        ACM["AWS Certificate Manager<br/>Wildcard TLS (*.yourdomain.com)"]
        SSM["AWS SSM Parameter Store<br/>DB Secrets & App Config"]

        subgraph VPC["Dedicated VPC (10.0.0.0/16) — Multi-AZ (2a / 2b)"]
            subgraph PublicTier["Public Subnets (10.0.3.0/24, 10.0.4.0/24)"]
                NLB["AWS Network Load Balancer (Envoy)<br/>SG: tcp/80, tcp/443 (0.0.0.0/0)"]
                Jumpbox["Jumpbox Host (t4g.micro)<br/>SG: tcp/22 (Admin CIDR) + SSM"]
                NAT["NAT Gateway<br/>Outbound Egress Only"]
            end

            subgraph PrivateTier["Private Subnets (10.0.0.0/24, 10.0.1.0/24)"]
                subgraph EKS["Amazon EKS Cluster (v1.32) + Pod Identity Agent"]
                    subgraph EnvoyNS["Namespace: envoy-gateway-system"]
                        Envoy["Envoy Proxy & Gateway Controller<br/>:80 -> 301 HTTPS | :443 -> TLS Terminate"]
                        ExtDNS["ExternalDNS Controller"]
                    end

                    subgraph ProdNG["Node Group: production (node.pool=production-np)"]
                        ProdPods["Namespace: production<br/>App / API / Portal Pods"]
                    end

                    subgraph StageNG["Node Group: staging (node.pool=staging-np)"]
                        StagePods["Namespace: staging<br/>Staging App / API Pods"]
                    end

                    subgraph ObsNS["Namespace: monitoring"]
                        Alloy["Grafana Alloy<br/>Metrics & Logs Collector"]
                    end
                end

                RDS[("RDS PostgreSQL (Private)<br/>publicly_accessible = false<br/>SG: tcp/5432 from EKS & Jumpbox")]
            end
        end
    end

    Internet -->|DNS Query| R53
    Internet -->|:80 / :443| NLB
    Admin -->|SSH :22 / SSM| Jumpbox

    ACM -.->|TLS Cert| NLB
    NLB --> Envoy
    Envoy -->|301 Redirect (:80)| Internet
    Envoy -->|HTTPRoute (:443)| ProdPods
    Envoy -->|HTTPRoute (:443)| StagePods

    ExtDNS -.->|Manage Alias Records| R53
    ProdPods -->|tcp/5432| RDS
    StagePods -->|tcp/5432| RDS
    ProdPods -.->|Read Secrets| SSM
    Jumpbox -.->|kubectl / helm| EKS
    PrivateTier -->|Outbound Updates| NAT
