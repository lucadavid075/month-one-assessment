output "vpc_id" {
  description = "ID of the TechCorp VPC"
  value       = aws_vpc.main.id
}

output "load_balancer_dns_name" {
  description = "DNS name of the Application Load Balancer – open this in a browser"
  value       = aws_lb.main.dns_name
}

output "bastion_public_ip" {
  description = "Public (Elastic) IP of the Bastion host"
  value       = aws_eip.bastion.public_ip
}

output "web_server_1_private_ip" {
  description = "Private IP of Web Server 1 (AZ-a)"
  value       = aws_instance.web_server_1.private_ip
}

output "web_server_2_private_ip" {
  description = "Private IP of Web Server 2 (AZ-b)"
  value       = aws_instance.web_server_2.private_ip
}

output "db_server_private_ip" {
  description = "Private IP of the Database Server"
  value       = aws_instance.db_server.private_ip
}

output "alb_url" {
  description = "Full URL to the load-balanced web application"
  value       = "http://${aws_lb.main.dns_name}"
}

output "ssh_instructions" {
  description = "SSH Instructions - Use Keypair for bastion and password authentication for web and dev servers"
  value       = <<-EOT
    # 1. SSH to Bastion (use your key created from aws)
    ssh -i <your-keypair> ec2-user@${aws_eip.bastion.public_ip}

    # 2. From Bastion, SSH to Web Server 1 
    ssh techcorpweb@${aws_instance.web_server_1.private_ip}
	
	# 2. From Bastion, SSH to Web Server 2 
    ssh techcorpweb@${aws_instance.web_server_2.private_ip}

    # 3. From Bastion, SSH to DB Server 
    ssh techcorpdb@${aws_instance.db_server.private_ip}

    # 4. Web Application URL
    http://${aws_lb.main.dns_name}
  EOT

}