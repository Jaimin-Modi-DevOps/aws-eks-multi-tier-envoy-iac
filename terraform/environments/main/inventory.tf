resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../../../ansible/inventory/hosts.yml"
  file_permission = "0644"

  content = yamlencode({
    all = {
      vars = {
        ansible_python_interpreter = "/usr/bin/python3"
        aws_region                 = var.aws_region
        project_name               = var.project_name
        eks_cluster_name           = module.eks.cluster_name
        domain_name                = var.domain_name
        admin_cidr                 = var.admin_cidr
      }
      children = {
        jumpbox = {
          hosts = {
            "${var.project_name}-jumpbox" = {
              ansible_host                 = module.jumpbox.jumpbox_public_ip
              ansible_user                 = "ubuntu"
              ansible_ssh_private_key_file = var.jumpbox_ssh_key_path
              ansible_ssh_common_args      = "-o StrictHostKeyChecking=accept-new"
            }
          }
        }
      }
    }
  })
}