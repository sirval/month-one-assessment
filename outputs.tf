output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "load_balancer_dns_name" {
  description = "ALB DNS name - open this in your browser"
  value       = aws_lb.main.dns_name
}

output "bastion_public_ip" {
  description = "Bastion Host public IP - SSH here first"
  value       = aws_eip.bastion.public_ip
}

output "web_server_1_private_ip" {
  description = "Web Server 1 private IP (SSH from Bastion)"
  value       = aws_instance.web_1.private_ip
}

output "web_server_2_private_ip" {
  description = "Web Server 2 private IP (SSH from Bastion)"
  value       = aws_instance.web_2.private_ip
}

output "database_server_private_ip" {
  description = "DB Server private IP (SSH from Bastion)"
  value       = aws_instance.database.private_ip
}

output "alb_url" {
  description = "Full URL to access the web application"
  value       = "http://${aws_lb.main.dns_name}"
}