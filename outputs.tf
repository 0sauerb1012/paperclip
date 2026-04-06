output "ec2_public_ip" {
  description = "Public IP address of the Paperclip EC2 instance."
  value       = aws_instance.paperclip.public_ip
}

output "paperclip_url" {
  description = "Private lab URL for Paperclip."
  value       = "http://${aws_instance.paperclip.public_ip}:3100"
}

output "ssh_command" {
  description = "Example SSH command for the instance."
  value = var.public_key != "" ? format(
    "ssh ubuntu@%s",
    aws_instance.paperclip.public_ip
    ) : format(
    "ssh ubuntu@%s # no key pair was created because public_key was left empty",
    aws_instance.paperclip.public_ip
  )
}
