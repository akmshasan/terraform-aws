# Example: Using IAM instance profile module with for_each
# Uncomment to create multiple instance profiles

/*
# Define multiple instance profiles with different permissions
locals {
  instance_profiles = {
    bastion = {
      role_name = "bastion-instance-role"
      inline_policies = {
        tagging = jsonencode({
          Version = "2012-10-17"
          Statement = [{
            Effect   = "Allow"
            Action   = ["ec2:CreateTags", "ec2:DescribeTags"]
            Resource = "*"
          }]
        })
      }
      managed_policy_arns = {}
    }
    
    web_server = {
      role_name = "web-server-instance-role"
      inline_policies = {
        s3_access = jsonencode({
          Version = "2012-10-17"
          Statement = [{
            Effect   = "Allow"
            Action   = ["s3:GetObject", "s3:ListBucket"]
            Resource = ["arn:aws:s3:::my-app-bucket/*", "arn:aws:s3:::my-app-bucket"]
          }]
        })
        cloudwatch = jsonencode({
          Version = "2012-10-17"
          Statement = [{
            Effect = "Allow"
            Action = [
              "cloudwatch:PutMetricData",
              "logs:CreateLogGroup",
              "logs:CreateLogStream",
              "logs:PutLogEvents"
            ]
            Resource = "*"
          }]
        })
      }
      managed_policy_arns = {
        ssm = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
      }
    }
    
    db_server = {
      role_name = "db-server-instance-role"
      inline_policies = {
        backup = jsonencode({
          Version = "2012-10-17"
          Statement = [{
            Effect = "Allow"
            Action = [
              "s3:PutObject",
              "s3:GetObject"
            ]
            Resource = "arn:aws:s3:::db-backup-bucket/*"
          }]
        })
      }
      managed_policy_arns = {
        ssm        = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
        cloudwatch = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
      }
    }
  }
}

# Create all instance profiles using for_each
module "instance_profiles" {
  source   = "../modules/iam_instance_profile"
  for_each = local.instance_profiles

  role_name              = each.value.role_name
  instance_profile_name  = "${each.value.role_name}-profile"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  inline_policies     = each.value.inline_policies
  managed_policy_arns = each.value.managed_policy_arns

  tags = merge(local.common_tags, {
    Name = each.value.role_name
    Type = each.key
  })
}

# Example: Using the profiles in launch templates
module "web_server_launch_template" {
  source = "../modules/launch_template"

  name_prefix   = "web-server-"
  image_id      = data.aws_ami.this["amazon_linux_2023_x86"].id
  instance_type = "t3.small"

  # Reference the instance profile created by for_each
  iam_instance_profile_name = module.instance_profiles["web_server"].instance_profile_name

  security_group_ids          = [module.web_server_sg.id]
  associate_public_ip_address = false

  user_data = templatefile("${path.module}/user-data-web.sh", {
    authorized_keys = local.web_server_authorized_keys
  })

  tags = merge(local.common_tags, {
    Name = "web-server"
    Role = "WebServer"
  })

  template_tags = local.common_tags
}

module "db_server_launch_template" {
  source = "../modules/launch_template"

  name_prefix   = "db-server-"
  image_id      = data.aws_ami.this["amazon_linux_2023_x86"].id
  instance_type = "t3.medium"

  # Reference the instance profile created by for_each
  iam_instance_profile_name = module.instance_profiles["db_server"].instance_profile_name

  security_group_ids          = [module.db_server_sg.id]
  associate_public_ip_address = false

  tags = merge(local.common_tags, {
    Name = "db-server"
    Role = "DatabaseServer"
  })

  template_tags = local.common_tags
}

# Outputs to show all created profiles
output "instance_profile_names" {
  description = "Map of instance profile names"
  value = {
    for k, v in module.instance_profiles : k => v.instance_profile_name
  }
}

output "instance_profile_arns" {
  description = "Map of instance profile ARNs"
  value = {
    for k, v in module.instance_profiles : k => v.instance_profile_arn
  }
}
*/
