output "instances" {
  description = "Map of instance attributes"
  value = {
    for k, v in aws_instance.this : k => {
      id                           = v.id
      arn                          = v.arn
      private_ip                   = v.private_ip
      public_ip                    = v.public_ip
      private_dns                  = v.private_dns
      public_dns                   = v.public_dns
      availability_zone            = v.availability_zone
      instance_state               = v.instance_state
      primary_network_interface_id = v.primary_network_interface_id
    }
  }
}

output "instance_ids" {
  description = "Map of instance IDs"
  value       = { for k, v in aws_instance.this : k => v.id }
}

output "private_ips" {
  description = "Map of private IP addresses"
  value       = { for k, v in aws_instance.this : k => v.private_ip }
}

output "public_ips" {
  description = "Map of public IP addresses"
  value       = { for k, v in aws_instance.this : k => v.public_ip }
}
