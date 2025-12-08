# Data source for AMIs using for_each
data "aws_ami" "this" {
  for_each = var.ami_configs

  most_recent = true
  owners      = [each.value.owner]

  filter {
    name   = "name"
    values = [each.value.name_pattern]
  }

  filter {
    name   = "virtualization-type"
    values = [each.value.virtualization]
  }

  filter {
    name   = "architecture"
    values = [each.value.architecture]
  }
}

# IAM instance profile for bastion
module "bastion_iam" {
  source = "../modules/iam_instance_profile"

  role_name             = "bastion-instance-role"
  instance_profile_name = "bastion-instance-profile"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  inline_policies = {
    tagging = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Action = [
            "ec2:CreateTags",
            "ec2:DescribeTags"
          ]
          Resource = "*"
        }
      ]
    })
  }

  tags = local.common_tags
}

# Security Group for Bastion
module "bastion_sg" {
  source = "../modules/security_group"

  name        = "bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = module.dev_vpc.vpc_id

  ingress_rules = [
    {
      description = "SSH from anywhere"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  tags = local.common_tags
}

# Launch Template for Bastion
module "bastion_launch_template" {
  source = "../modules/launch_template"

  name_prefix   = "bastion-lt-"
  image_id      = data.aws_ami.this["amazon_linux_2023_x86"].id
  instance_type = "t3.micro"

  security_group_ids          = [module.bastion_sg.id]
  associate_public_ip_address = true
  iam_instance_profile_name   = module.bastion_iam.instance_profile_name

  user_data = templatefile("${path.module}/user-data.sh", {
    authorized_keys = [for user in var.server_access["bastion"] : var.user_keys[user]]
  })

  tags = merge(local.common_tags, {
    Name = "bastion"
    Role = "bastion"
  })

  template_tags = local.common_tags
}

# Auto Scaling Group for Bastion
module "bastion_asg" {
  source = "../modules/asg"

  name_prefix         = "bastion-asg-"
  min_size            = 4 # One per AZ for HA
  max_size            = 8 # Two per AZ for scaling
  desired_capacity    = 4 # One per AZ (us-west-2a/b/c/d)
  vpc_zone_identifier = values(module.dev_subnets["public"].subnet_ids)

  launch_template_id      = module.bastion_launch_template.id
  launch_template_version = "$Latest"

  target_group_arns         = [module.bastion_nlb.target_group_arns["bastion"]]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  tags = {
    Name        = "bastion-${substr(data.aws_availability_zones.available.names[0], -1, 1)}" # Will be overridden per instance
    Environment = local.common_tags.Environment
    Role        = "bastion"
  }
}

# Network Load Balancer for Bastion
module "bastion_nlb" {
  source = "../modules/nlb"

  name     = "bastion-nlb"
  internal = false
  subnets  = values(module.dev_subnets["public"].subnet_ids)
  vpc_id   = module.dev_vpc.vpc_id

  enable_deletion_protection       = false
  enable_cross_zone_load_balancing = true

  target_groups = {
    bastion = {
      port                = 22
      protocol            = "TCP"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      interval            = 30
    }
  }

  listeners = {
    ssh = {
      port             = 22
      protocol         = "TCP"
      target_group_key = "bastion"
    }
  }

  tags = merge(local.common_tags, {
    Name = "bastion-nlb"
  })
}
