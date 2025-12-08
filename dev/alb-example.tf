# Example Application Load Balancer configuration
# Uncomment to deploy ALB with web servers

/*
# Security group for ALB
module "web_alb_sg" {
  source = "../modules/security_group"

  name        = "web-alb-sg"
  description = "Security group for web application load balancer"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTP access from internet"
    }
    https = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTPS access from internet"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  }

  tags = merge(
    local.common_tags,
    {
      Name = "web-alb-sg"
    }
  )
}

# Security group for web servers
module "web_server_sg" {
  source = "../modules/security_group"

  name        = "web-server-sg"
  description = "Security group for web servers"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    http_from_alb = {
      from_port                = 80
      to_port                  = 80
      protocol                 = "tcp"
      source_security_group_id = module.web_alb_sg.security_group_id
      description              = "HTTP from ALB"
    }
    ssh_from_bastion = {
      from_port                = 22
      to_port                  = 22
      protocol                 = "tcp"
      source_security_group_id = module.bastion_sg.security_group_id
      description              = "SSH from bastion"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  }

  tags = merge(
    local.common_tags,
    {
      Name = "web-server-sg"
    }
  )
}

# Get authorized keys for web server users
locals {
  web_server_authorized_users = try(var.server_access["web-server"], [])
  web_server_authorized_keys = join("\n", [
    for user in local.web_server_authorized_users :
    var.user_keys[user]
    if contains(keys(var.user_keys), user)
  ])
}

# User data for web servers
data "template_file" "web_server_user_data" {
  template = file("${path.module}/user-data.sh")

  vars = {
    authorized_keys = local.web_server_authorized_keys
  }
}

# Launch template for web servers
module "web_server_launch_template" {
  source = "../modules/launch_template"

  name_prefix                 = "web-server-"
  image_id                    = data.aws_ami.this["amazon_linux_2023_x86"].id
  instance_type               = "t3.small"
  security_group_ids          = [module.web_server_sg.security_group_id]
  associate_public_ip_address = false # Web servers in private subnets

  user_data = templatefile("${path.module}/user-data-web.sh", {
    authorized_keys = local.web_server_authorized_keys
  })

  block_device_mappings = [
    {
      device_name = "/dev/xvda"
      ebs = {
        volume_size           = 20
        volume_type           = "gp3"
        delete_on_termination = true
        encrypted             = true
      }
    }
  ]

  tags = merge(
    local.common_tags,
    {
      Name = "web-server"
      Role = "WebServer"
    }
  )

  template_tags = merge(
    local.common_tags,
    {
      Name = "web-server-launch-template"
    }
  )
}

# Auto Scaling Group for web servers
module "web_server_asg" {
  source = "../modules/asg"

  name                      = "web-server-asg"
  launch_template_id        = module.web_server_launch_template.id
  launch_template_version   = "$Latest"
  
  min_size         = 2
  max_size         = 6
  desired_capacity = 2

  vpc_zone_identifier = [
    aws_subnet.private["us-west-2a"].id,
    aws_subnet.private["us-west-2b"].id
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300
  wait_for_capacity_timeout = "10m"

  target_group_arns = [
    module.web_alb.target_group_arns["web"]
  ]

  tags = {
    Name        = "web-server"
    Environment = "dev"
    Role        = "WebServer"
    ManagedBy   = "Terraform"
  }
}

# Application Load Balancer with multiple patterns
module "web_alb" {
  source = "../modules/alb"

  name               = "web-alb"
  internal           = false
  security_group_ids = [module.web_alb_sg.security_group_id]
  subnet_ids = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]
  vpc_id = aws_vpc.main.id

  enable_deletion_protection       = false
  enable_cross_zone_load_balancing = true
  enable_http2                     = true
  idle_timeout                     = 60
  drop_invalid_header_fields       = true

  # Target groups
  target_groups = {
    web = {
      name                          = "web-tg"
      port                          = 80
      protocol                      = "HTTP"
      target_type                   = "instance"
      deregistration_delay          = 30
      load_balancing_algorithm_type = "round_robin"
      health_check = {
        enabled             = true
        healthy_threshold   = 2
        unhealthy_threshold = 2
        timeout             = 5
        interval            = 30
        path                = "/health"
        port                = "traffic-port"
        protocol            = "HTTP"
        matcher             = "200"
      }
      stickiness = {
        type            = "lb_cookie"
        cookie_duration = 86400
        enabled         = true
      }
    }
    api = {
      name                          = "api-tg"
      port                          = 80
      protocol                      = "HTTP"
      target_type                   = "instance"
      deregistration_delay          = 30
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        enabled             = true
        healthy_threshold   = 2
        unhealthy_threshold = 2
        timeout             = 5
        interval            = 30
        path                = "/api/health"
        port                = "traffic-port"
        protocol            = "HTTP"
        matcher             = "200"
      }
    }
  }

  # Listeners
  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      default_action = {
        type = "redirect"
        redirect = {
          port        = "443"
          protocol    = "HTTPS"
          status_code = "HTTP_301"
        }
      }
    }
    # Uncomment when you have an SSL certificate
    # https = {
    #   port            = 443
    #   protocol        = "HTTPS"
    #   ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
    #   certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"
    #   default_action = {
    #     type             = "forward"
    #     target_group_key = "web"
    #   }
    # }
  }

  # Listener rules for path-based routing
  # Uncomment when HTTPS listener is enabled
  # listener_rules = {
  #   api_route = {
  #     listener_key = "https"
  #     priority     = 100
  #     actions = [
  #       {
  #         type             = "forward"
  #         target_group_key = "api"
  #       }
  #     ]
  #     conditions = [
  #       {
  #         path_pattern = {
  #           values = ["/api/*"]
  #         }
  #       }
  #     ]
  #   }
  #   admin_ip_restriction = {
  #     listener_key = "https"
  #     priority     = 50
  #     actions = [
  #       {
  #         type = "fixed-response"
  #         fixed_response = {
  #           content_type = "text/plain"
  #           message_body = "Access Denied"
  #           status_code  = "403"
  #         }
  #       }
  #     ]
  #     conditions = [
  #       {
  #         path_pattern = {
  #           values = ["/admin/*"]
  #         }
  #       },
  #       {
  #         source_ip = {
  #           values = ["203.0.113.0/24"] # Your office IP range
  #         }
  #       }
  #     ]
  #   }
  # }

  tags = merge(
    local.common_tags,
    {
      Name = "web-alb"
    }
  )
}

# Output ALB DNS
output "web_alb_dns" {
  description = "DNS name of the web application load balancer"
  value       = module.web_alb.alb_dns_name
}

output "web_alb_url" {
  description = "URL of the web application"
  value       = "http://${module.web_alb.alb_dns_name}"
}
*/
