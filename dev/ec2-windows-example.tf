# Example Windows instance configuration
# Uncomment to deploy Windows instances

/*
# Security group for Windows instances (RDP access)
module "windows_sg" {
  source = "../modules/security_group"

  name        = "windows-rdp-sg"
  description = "Security group for Windows instances with RDP access"
  vpc_id      = aws_vpc.main.id

  ingress_rules = {
    rdp = {
      from_port   = 3389
      to_port     = 3389
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"] # Restrict this in production!
      description = "RDP access"
    }
    ssh = {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"] # For OpenSSH Server
      description = "SSH access"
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
      Name = "windows-rdp-sg"
    }
  )
}

# Get authorized keys for all users that should access Windows servers
locals {
  windows_authorized_users = try(var.server_access["windows-server"], [])
  windows_authorized_keys = join("\n", [
    for user in local.windows_authorized_users :
    var.user_keys[user]
    if contains(keys(var.user_keys), user)
  ])
}

# Prepare Windows user data
data "template_file" "windows_user_data" {
  template = file("${path.module}/user-data-windows.ps1")

  vars = {
    authorized_keys = local.windows_authorized_keys
  }
}

# Launch template for Windows instances
module "windows_launch_template" {
  source = "../modules/launch_template"

  name_prefix        = "windows-server-"
  image_id           = data.aws_ami.this["windows_2022_x86"].id
  instance_type      = "t3.medium" # Windows needs more resources
  security_group_ids = [module.windows_sg.security_group_id]
  
  # Windows user-data uses PowerShell and needs special encoding
  user_data_base64 = base64encode(data.template_file.windows_user_data.rendered)

  block_device_mappings = [
    {
      device_name = "/dev/sda1"
      ebs = {
        volume_size           = 50 # Windows needs more space
        volume_type           = "gp3"
        delete_on_termination = true
        encrypted             = true
      }
    }
  ]

  tags = merge(
    local.common_tags,
    {
      Name = "windows-server"
      OS   = "Windows Server 2022"
    }
  )

  template_tags = merge(
    local.common_tags,
    {
      Name = "windows-server-launch-template"
    }
  )
}

# Auto Scaling Group for Windows instances
module "windows_asg" {
  source = "../modules/asg"

  name                = "windows-server-asg"
  launch_template_id  = module.windows_launch_template.id
  launch_template_version = "$Latest"
  
  min_size         = 1
  max_size         = 2
  desired_capacity = 1

  vpc_zone_identifier = [
    aws_subnet.public["us-west-2a"].id,
    aws_subnet.public["us-west-2b"].id
  ]

  health_check_type         = "EC2"
  health_check_grace_period = 300
  wait_for_capacity_timeout = "10m"

  tags = {
    Name        = "windows-server"
    Environment = "dev"
    OS          = "Windows Server 2022"
    ManagedBy   = "Terraform"
  }
}
*/
