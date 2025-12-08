output "bastion_nlb_dns" {
  description = "DNS name of the bastion Network Load Balancer"
  value       = module.bastion_nlb.nlb_dns_name
}

output "bastion_connection_command" {
  description = "Command to connect to bastion via NLB"
  value       = "ssh ec2-user@${module.bastion_nlb.nlb_dns_name}"
}

output "bastion_asg_name" {
  description = "Name of the bastion Auto Scaling Group"
  value       = module.bastion_asg.name
}
