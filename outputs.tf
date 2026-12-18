output "instance_id" {
  description = "ID of the created EC2 instance."
  value       = aws_instance.this.id
}

output "instance_ami_id" {
  description = "Ubuntu 24.04 LTS AMI selected in the configured region."
  value       = aws_instance.this.ami
}

output "instance_type" {
  description = "EC2 instance type."
  value       = aws_instance.this.instance_type
}

output "public_ip" {
  description = "Public IPv4 address, if public IP assignment is enabled."
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "Private IPv4 address of the EC2 instance."
  value       = aws_instance.this.private_ip
}

output "ssh_command" {
  description = "SSH command when the private key is stored under ~/.ssh with the key pair name."
  value       = var.associate_public_ip ? "ssh -i ~/.ssh/${var.key_pair_name}.pem ubuntu@${aws_instance.this.public_ip}" : null
}

output "second_instance_id" {
  description = "ID of the second Ubuntu EC2 instance."
  value       = aws_instance.second.id
}

output "second_public_ip" {
  description = "Public IPv4 address of the second instance, if enabled."
  value       = aws_instance.second.public_ip
}

output "second_ssh_command" {
  description = "SSH command for the second instance when it has a public IP."
  value       = var.associate_public_ip ? "ssh -i ~/.ssh/${var.key_pair_name}.pem ubuntu@${aws_instance.second.public_ip}" : null
}
