# Internal Application Load Balancer Examples
# Shows different patterns for internal-only ALBs

/*
# ============================================
# Pattern 1: Internal ALB for Microservices
# Use case: Service-to-service communication
# ============================================

module "internal_microservices_alb_sg" {
  source = "../modules/security_group"

  name        = "internal-microservices-alb-sg"
  description = "Security group for internal microservices ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    http_from_vpc = {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [aws_vpc.main.cidr_block]
      description = "HTTP from VPC"
    }
    https_from_vpc = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [aws_vpc.main.cidr_block]
      description = "HTTPS from VPC"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound"
    }
  }

  tags = merge(local.common_tags, { Name = "internal-microservices-alb-sg" })
}

module "internal_microservices_alb" {
  source = "../modules/alb"

  name     = "internal-microservices-alb"
  internal = true # Internal-only

  security_group_ids = [module.internal_microservices_alb_sg.security_group_id]
  
  # Use PRIVATE subnets for internal ALB
  subnet_ids = [
    aws_subnet.private["us-west-2a"].id,
    aws_subnet.private["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  enable_cross_zone_load_balancing = true
  idle_timeout                     = 120

  target_groups = {
    user_service = {
      name                          = "user-service-tg"
      port                          = 8080
      protocol                      = "HTTP"
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        path                = "/actuator/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 3
        matcher             = "200"
      }
    }
    order_service = {
      name                          = "order-service-tg"
      port                          = 8080
      protocol                      = "HTTP"
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        path                = "/actuator/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 3
        matcher             = "200"
      }
    }
    payment_service = {
      name                          = "payment-service-tg"
      port                          = 8080
      protocol                      = "HTTP"
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        path                = "/actuator/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 3
        matcher             = "200"
      }
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      default_action = {
        type = "fixed-response"
        fixed_response = {
          content_type = "application/json"
          message_body = "{\"error\":\"Service not found\"}"
          status_code  = "404"
        }
      }
    }
  }

  listener_rules = {
    user_service = {
      listener_key = "http"
      priority     = 100
      actions = [{
        type             = "forward"
        target_group_key = "user_service"
      }]
      conditions = [{
        path_pattern = {
          values = ["/users/*", "/auth/*"]
        }
      }]
    }
    order_service = {
      listener_key = "http"
      priority     = 200
      actions = [{
        type             = "forward"
        target_group_key = "order_service"
      }]
      conditions = [{
        path_pattern = {
          values = ["/orders/*"]
        }
      }]
    }
    payment_service = {
      listener_key = "http"
      priority     = 300
      actions = [{
        type             = "forward"
        target_group_key = "payment_service"
      }]
      conditions = [{
        path_pattern = {
          values = ["/payments/*"]
        }
      }]
    }
  }

  tags = merge(local.common_tags, {
    Name        = "internal-microservices-alb"
    Environment = "dev"
    Type        = "Internal"
  })
}

# ============================================
# Pattern 2: Internal ALB for Admin Panel
# Use case: Admin interface accessible only from VPN/bastion
# ============================================

module "internal_admin_alb_sg" {
  source = "../modules/security_group"

  name        = "internal-admin-alb-sg"
  description = "Security group for internal admin ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    https_from_bastion = {
      from_port                = 443
      to_port                  = 443
      protocol                 = "tcp"
      source_security_group_id = module.bastion_sg.security_group_id
      description              = "HTTPS from bastion only"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound"
    }
  }

  tags = merge(local.common_tags, { Name = "internal-admin-alb-sg" })
}

module "internal_admin_alb" {
  source = "../modules/alb"

  name     = "internal-admin-alb"
  internal = true

  security_group_ids = [module.internal_admin_alb_sg.security_group_id]
  
  subnet_ids = [
    aws_subnet.private["us-west-2a"].id,
    aws_subnet.private["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  enable_deletion_protection = true # Protect admin interface
  idle_timeout              = 300  # 5 minutes for admin sessions

  target_groups = {
    admin = {
      name     = "admin-panel-tg"
      port     = 443
      protocol = "HTTPS"
      stickiness = {
        type            = "lb_cookie"
        cookie_duration = 3600 # 1 hour session
        enabled         = true
      }
      health_check = {
        path                = "/admin/health"
        protocol            = "HTTPS"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 2
        matcher             = "200"
      }
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/admin-cert"
      default_action = {
        type             = "forward"
        target_group_key = "admin"
      }
    }
  }

  tags = merge(local.common_tags, {
    Name       = "internal-admin-alb"
    Access     = "Restricted"
    Compliance = "PCI-DSS"
  })
}

# ============================================
# Pattern 3: Internal ALB for Database Proxy
# Use case: RDS Proxy or connection pooling layer
# ============================================

module "internal_db_proxy_alb" {
  source = "../modules/alb"

  name     = "internal-db-proxy-alb"
  internal = true

  security_group_ids = [module.internal_db_proxy_alb_sg.security_group_id]
  
  # Use dedicated database subnets
  subnet_ids = [
    aws_subnet.rds["us-west-2a"].id,
    aws_subnet.rds["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  # TCP load balancing for database connections
  target_groups = {
    postgres_read_replicas = {
      name                 = "postgres-read-tg"
      port                 = 5432
      protocol             = "TCP" # Note: ALB doesn't support TCP, use NLB for this
      target_type          = "ip"
      deregistration_delay = 60
      health_check = {
        protocol            = "TCP"
        port                = 5432
        interval            = 30
        healthy_threshold   = 3
        unhealthy_threshold = 3
      }
    }
  }

  # Note: This example won't work with ALB - shown for completeness
  # For database proxy, use NLB module instead

  tags = merge(local.common_tags, {
    Name    = "internal-db-proxy-alb"
    Purpose = "Database Connection Pool"
  })
}

module "internal_db_proxy_alb_sg" {
  source = "../modules/security_group"

  name        = "internal-db-proxy-alb-sg"
  description = "Security group for internal database proxy ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    postgres_from_app = {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = [aws_subnet.private["us-west-2a"].cidr_block, aws_subnet.private["us-west-2b"].cidr_block]
      description = "PostgreSQL from application subnets"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound"
    }
  }

  tags = merge(local.common_tags, { Name = "internal-db-proxy-alb-sg" })
}

# ============================================
# Pattern 4: Internal ALB for Legacy Apps
# Use case: Internal applications without HTTPS support
# ============================================

module "internal_legacy_alb" {
  source = "../modules/alb"

  name     = "internal-legacy-alb"
  internal = true

  security_group_ids = [module.internal_legacy_alb_sg.security_group_id]
  
  subnet_ids = [
    aws_subnet.private["us-west-2a"].id,
    aws_subnet.private["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  target_groups = {
    legacy_app = {
      name     = "legacy-app-tg"
      port     = 8080
      protocol = "HTTP"
      health_check = {
        path                = "/"
        interval            = 60
        timeout             = 10
        healthy_threshold   = 2
        unhealthy_threshold = 5
        matcher             = "200-399"
      }
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      default_action = {
        type             = "forward"
        target_group_key = "legacy_app"
      }
    }
  }

  tags = merge(local.common_tags, {
    Name   = "internal-legacy-alb"
    Type   = "Legacy"
    Status = "Migration Planned"
  })
}

module "internal_legacy_alb_sg" {
  source = "../modules/security_group"

  name        = "internal-legacy-alb-sg"
  description = "Security group for internal legacy ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    http_from_private = {
      from_port = 80
      to_port   = 80
      protocol  = "tcp"
      cidr_blocks = [
        aws_subnet.private["us-west-2a"].cidr_block,
        aws_subnet.private["us-west-2b"].cidr_block
      ]
      description = "HTTP from private subnets"
    }
  }

  egress_rules = {
    all = {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound"
    }
  }

  tags = merge(local.common_tags, { Name = "internal-legacy-alb-sg" })
}

# ============================================
# Outputs
# ============================================

output "internal_microservices_alb_dns" {
  description = "DNS name for internal microservices ALB"
  value       = module.internal_microservices_alb.alb_dns_name
}

output "internal_admin_alb_dns" {
  description = "DNS name for internal admin ALB"
  value       = module.internal_admin_alb.alb_dns_name
}

output "internal_microservices_url" {
  description = "Internal URL for microservices"
  value       = "http://${module.internal_microservices_alb.alb_dns_name}"
}

output "internal_admin_url" {
  description = "Internal URL for admin panel"
  value       = "https://${module.internal_admin_alb.alb_dns_name}/admin"
}
*/
