# External Application Load Balancer Examples
# Shows different patterns for internet-facing ALBs

/*
# ============================================
# Pattern 1: Simple External ALB with Auto Scaling
# Use case: Public web application
# ============================================

module "external_web_alb_sg" {
  source = "../modules/security_group"

  name        = "external-web-alb-sg"
  description = "Security group for external web ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTP from internet"
    }
    https = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTPS from internet"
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

  tags = merge(local.common_tags, { Name = "external-web-alb-sg" })
}

module "external_web_alb" {
  source = "../modules/alb"

  name     = "external-web-alb"
  internal = false # Internet-facing

  security_group_ids = [module.external_web_alb_sg.security_group_id]
  
  # Use PUBLIC subnets for external ALB
  subnet_ids = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  enable_deletion_protection = false # Set true in production
  enable_http2              = true
  idle_timeout              = 60

  target_groups = {
    web = {
      name     = "external-web-tg"
      port     = 80
      protocol = "HTTP"
      health_check = {
        path                = "/health"
        interval            = 30
        timeout             = 5
        healthy_threshold   = 2
        unhealthy_threshold = 2
        matcher             = "200"
      }
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      default_action = {
        type             = "forward"
        target_group_key = "web"
      }
    }
  }

  tags = merge(local.common_tags, { Name = "external-web-alb" })
}

# ============================================
# Pattern 2: External ALB with CloudFront Integration
# Use case: Global CDN with regional ALB origin
# ============================================

module "external_cdn_alb" {
  source = "../modules/alb"

  name     = "external-cdn-alb"
  internal = false

  security_group_ids = [module.external_cdn_alb_sg.security_group_id]
  
  # Public subnets
  subnet_ids = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  # Access logs for compliance
  access_logs_enabled = true
  access_logs_bucket  = "your-alb-logs-bucket"
  access_logs_prefix  = "external-cdn-alb"

  target_groups = {
    web = {
      name     = "cdn-web-tg"
      port     = 80
      protocol = "HTTP"
      stickiness = {
        type            = "lb_cookie"
        cookie_duration = 3600 # 1 hour
        enabled         = true
      }
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/your-cert"
      default_action = {
        type             = "forward"
        target_group_key = "web"
      }
    }
  }

  tags = merge(local.common_tags, {
    Name    = "external-cdn-alb"
    Purpose = "CloudFront Origin"
  })
}

# Security group for ALB with CloudFront
module "external_cdn_alb_sg" {
  source = "../modules/security_group"

  name        = "external-cdn-alb-sg"
  description = "Security group for external ALB used with CloudFront"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    https_cloudfront = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      # CloudFront prefix list - replace with actual CloudFront IPs or prefix list
      cidr_blocks = ["0.0.0.0/0"] # In production, use CloudFront prefix list
      description = "HTTPS from CloudFront"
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

  tags = merge(local.common_tags, { Name = "external-cdn-alb-sg" })
}

# ============================================
# Pattern 3: External ALB with WAF Protection
# Use case: Public API with DDoS and attack protection
# ============================================

# WAF Web ACL (placeholder - you'll need to create the WAF resources)
# resource "aws_wafv2_web_acl" "api" {
#   name  = "external-api-waf"
#   scope = "REGIONAL"
#   # ... WAF rules configuration
# }

module "external_api_alb" {
  source = "../modules/alb"

  name     = "external-api-alb"
  internal = false

  security_group_ids = [module.external_api_alb_sg.security_group_id]
  
  subnet_ids = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  enable_deletion_protection = true # Protect production API
  drop_invalid_header_fields = true # Security best practice
  idle_timeout              = 120   # Longer timeout for API calls

  target_groups = {
    api_v1 = {
      name                          = "api-v1-tg"
      port                          = 8080
      protocol                      = "HTTP"
      deregistration_delay          = 30
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        path                = "/api/v1/health"
        interval            = 15
        timeout             = 10
        healthy_threshold   = 2
        unhealthy_threshold = 3
        matcher             = "200"
      }
    }
    api_v2 = {
      name                          = "api-v2-tg"
      port                          = 8080
      protocol                      = "HTTP"
      deregistration_delay          = 30
      load_balancing_algorithm_type = "least_outstanding_requests"
      health_check = {
        path                = "/api/v2/health"
        interval            = 15
        timeout             = 10
        healthy_threshold   = 2
        unhealthy_threshold = 3
        matcher             = "200"
      }
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/your-cert"
      default_action = {
        type = "fixed-response"
        fixed_response = {
          content_type = "application/json"
          message_body = "{\"error\":\"Not Found\"}"
          status_code  = "404"
        }
      }
    }
  }

  listener_rules = {
    api_v1 = {
      listener_key = "https"
      priority     = 100
      actions = [{
        type             = "forward"
        target_group_key = "api_v1"
      }]
      conditions = [{
        path_pattern = {
          values = ["/api/v1/*"]
        }
      }]
    }
    api_v2 = {
      listener_key = "https"
      priority     = 200
      actions = [{
        type             = "forward"
        target_group_key = "api_v2"
      }]
      conditions = [{
        path_pattern = {
          values = ["/api/v2/*"]
        }
      }]
    }
    # Rate limiting by redirecting specific paths
    health_check = {
      listener_key = "https"
      priority     = 50
      actions = [{
        type = "fixed-response"
        fixed_response = {
          content_type = "application/json"
          message_body = "{\"status\":\"healthy\"}"
          status_code  = "200"
        }
      }]
      conditions = [{
        path_pattern = {
          values = ["/health"]
        }
      }]
    }
  }

  tags = merge(local.common_tags, {
    Name        = "external-api-alb"
    Environment = "production"
    Protected   = "WAF"
  })
}

module "external_api_alb_sg" {
  source = "../modules/security_group"

  name        = "external-api-alb-sg"
  description = "Security group for external API ALB"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    https = {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTPS from internet"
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

  tags = merge(local.common_tags, { Name = "external-api-alb-sg" })
}

# ============================================
# Pattern 4: Multi-Domain External ALB
# Use case: Multiple websites/apps on same ALB
# ============================================

module "external_multi_domain_alb" {
  source = "../modules/alb"

  name     = "external-multi-domain-alb"
  internal = false

  security_group_ids = [module.external_web_alb_sg.security_group_id]
  
  subnet_ids = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]
  
  vpc_id = aws_vpc.main.id

  target_groups = {
    app1 = {
      name     = "app1-tg"
      port     = 80
      protocol = "HTTP"
      health_check = {
        path    = "/health"
        matcher = "200"
      }
    }
    app2 = {
      name     = "app2-tg"
      port     = 80
      protocol = "HTTP"
      health_check = {
        path    = "/health"
        matcher = "200"
      }
    }
  }

  listeners = {
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
      certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/default-cert"
      default_action = {
        type             = "forward"
        target_group_key = "app1"
      }
    }
  }

  listener_rules = {
    app2_domain = {
      listener_key = "https"
      priority     = 100
      actions = [{
        type             = "forward"
        target_group_key = "app2"
      }]
      conditions = [{
        host_header = {
          values = ["app2.example.com", "www.app2.example.com"]
        }
      }]
    }
    # Redirect www to non-www
    www_redirect = {
      listener_key = "https"
      priority     = 50
      actions = [{
        type = "redirect"
        redirect = {
          protocol    = "HTTPS"
          port        = "443"
          host        = "example.com"
          path        = "/#{path}"
          query       = "#{query}"
          status_code = "HTTP_301"
        }
      }]
      conditions = [{
        host_header = {
          values = ["www.example.com"]
        }
      }]
    }
  }

  tags = merge(local.common_tags, {
    Name    = "external-multi-domain-alb"
    Purpose = "Multi-tenant hosting"
  })
}

# ============================================
# Outputs
# ============================================

output "external_web_alb_dns" {
  description = "DNS name for external web ALB"
  value       = module.external_web_alb.alb_dns_name
}

output "external_api_alb_dns" {
  description = "DNS name for external API ALB"
  value       = module.external_api_alb.alb_dns_name
}

output "external_web_url" {
  description = "Public URL for web application"
  value       = "http://${module.external_web_alb.alb_dns_name}"
}

output "external_api_url" {
  description = "Public URL for API"
  value       = "https://${module.external_api_alb.alb_dns_name}"
}
*/
