output "jumpbox_instance_id" {
  description = "EC2 Instance ID of the Jumpbox"
  value       = aws_instance.jumpbox.id
}

output "jumpbox_public_ip" {
  description = "Elastic IP address of the Jumpbox"
  value       = aws_eip.jumpbox.public_ip
}

output "jumpbox_private_ip" {
  description = "Private VPC IP address of the Jumpbox"
  value       = aws_instance.jumpbox.private_ip
}

output "jumpbox_role_arn" {
  description = "IAM Role ARN attached to the Jumpbox (granted EKS admin access)"
  value       = aws_iam_role.jumpbox.arn
}