# AWS Organization and Organizational Units
module "organization" {
  source = "../modules/organization"

  organization_feature_set = var.organization_feature_set
  organizational_units     = ["Security", "Infrastructure", "Workloads", "Suspended"]

  tags = var.tags
}

# Member Accounts
module "member_accounts" {
  source = "../modules/member-account"

  for_each = var.member_accounts

  account_name           = "${each.key}-account"
  email                  = each.value.email
  organizational_unit_id = module.organization.organizational_unit_ids[each.value.organizational_unit]

  tags = merge(
    var.tags,
    {
      Name        = "${each.key}-account"
      Environment = each.key
      OU          = each.value.organizational_unit
    }
  )

  depends_on = [module.organization]
}

# Locals for account IDs
locals {
  account_ids = {
    for name, account in module.member_accounts : name => account.account_id
  }

  security_account_id = try(local.account_ids["security"], "")
  logging_account_id  = try(local.account_ids["logging"], "")
}

# Centralized Logging
module "centralized_logging" {
  source = "../modules/centralized-logging"

  count = var.enable_cloudtrail || var.enable_config ? 1 : 0

  bucket_name        = "aws-logs-${local.logging_account_id != null ? local.logging_account_id : module.organization.root_account_id}-${var.aws_region}"
  log_retention_days = var.log_retention_days
  enable_cloudtrail  = var.enable_cloudtrail
  enable_config      = var.enable_config

  tags = var.tags
}

# Security Services
module "security_services" {
  source = "../modules/security-services"

  count = var.enable_cloudtrail || var.enable_guardduty || var.enable_config || var.enable_security_hub ? 1 : 0

  log_bucket_name     = try(module.centralized_logging[0].bucket_name, "")
  enable_cloudtrail   = var.enable_cloudtrail
  enable_guardduty    = var.enable_guardduty
  enable_config       = var.enable_config
  enable_security_hub = var.enable_security_hub
  security_account_id = local.security_account_id

  tags = var.tags

  depends_on = [module.centralized_logging, module.member_accounts]
}

# Service Control Policies
module "scp_deny_regions" {
  source = "../modules/scp"

  policy_name        = "DenyOperationsOutsideAllowedRegions"
  policy_description = "Deny all operations outside allowed regions except for global services"
  target_ids = {
    workloads = module.organization.organizational_unit_ids["Workloads"]
  }

  policy_content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyAllOutsideAllowedRegions"
        Effect = "Deny"
        NotAction = [
          "a4b:*", "acm:*", "aws-marketplace-management:*", "aws-marketplace:*",
          "aws-portal:*", "budgets:*", "ce:*", "chime:*", "cloudfront:*",
          "config:*", "cur:*", "directconnect:*", "ec2:DescribeRegions",
          "ec2:DescribeTransitGateways", "ec2:DescribeVpnGateways", "fms:*",
          "globalaccelerator:*", "health:*", "iam:*", "importexport:*",
          "kms:*", "mobileanalytics:*", "networkmanager:*", "organizations:*",
          "pricing:*", "route53:*", "route53domains:*", "s3:GetAccountPublic*",
          "s3:ListAllMyBuckets", "s3:PutAccountPublic*", "shield:*", "sts:*",
          "support:*", "trustedadvisor:*", "waf-regional:*", "waf:*",
          "wafv2:*", "wellarchitected:*"
        ]
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "aws:RequestedRegion" = var.allowed_regions
          }
        }
      }
    ]
  })

  tags = var.tags

  depends_on = [module.organization]
}

module "scp_require_mfa" {
  source = "../modules/scp"

  policy_name        = "RequireMFAForSensitiveOperations"
  policy_description = "Require MFA for sensitive operations like IAM changes"
  target_ids = {
    workloads = module.organization.organizational_unit_ids["Workloads"]
  }

  policy_content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyIAMChangesWithoutMFA"
        Effect = "Deny"
        Action = [
          "iam:CreateUser", "iam:DeleteUser", "iam:CreateAccessKey",
          "iam:DeleteAccessKey", "iam:CreateRole", "iam:DeleteRole",
          "iam:AttachUserPolicy", "iam:DetachUserPolicy",
          "iam:PutUserPolicy", "iam:DeleteUserPolicy"
        ]
        Resource = "*"
        Condition = {
          BoolIfExists = {
            "aws:MultiFactorAuthPresent" = "false"
          }
        }
      }
    ]
  })

  tags = var.tags

  depends_on = [module.organization]
}

module "scp_protect_security" {
  source = "../modules/scp"

  policy_name        = "ProtectSecurityServices"
  policy_description = "Prevent disabling CloudTrail, GuardDuty, Config, and Security Hub"
  target_ids = {
    security       = module.organization.organizational_unit_ids["Security"]
    infrastructure = module.organization.organizational_unit_ids["Infrastructure"]
    workloads      = module.organization.organizational_unit_ids["Workloads"]
  }

  policy_content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "PreventSecurityServiceDisabling"
        Effect = "Deny"
        Action = [
          "cloudtrail:DeleteTrail", "cloudtrail:StopLogging", "cloudtrail:UpdateTrail",
          "guardduty:DeleteDetector", "guardduty:DeleteMembers",
          "guardduty:DisassociateFromMasterAccount", "guardduty:DisassociateMembers",
          "guardduty:StopMonitoringMembers", "guardduty:UpdateDetector",
          "config:DeleteConfigRule", "config:DeleteConfigurationRecorder",
          "config:DeleteDeliveryChannel", "config:StopConfigurationRecorder",
          "securityhub:DeleteInvitations", "securityhub:DisableSecurityHub",
          "securityhub:DisassociateFromMasterAccount", "securityhub:DeleteMembers",
          "securityhub:DisassociateMembers"
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags

  depends_on = [module.organization]
}

module "scp_deny_root" {
  source = "../modules/scp"

  policy_name        = "DenyRootAccountUsage"
  policy_description = "Deny root account usage except for account management tasks"
  target_ids = {
    workloads = module.organization.organizational_unit_ids["Workloads"]
  }

  policy_content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyRootAccount"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          StringLike = {
            "aws:PrincipalArn" = "arn:aws:iam::*:root"
          }
        }
      }
    ]
  })

  tags = var.tags

  depends_on = [module.organization]
}

# Transit Gateway
module "transit_gateway" {
  source = "../modules/transit-gateway"

  count = var.enable_transit_gateway ? 1 : 0

  transit_gateway_name = "organization-transit-gateway"
  amazon_side_asn      = var.transit_gateway_asn
  organization_arn     = module.organization.organization_arn
  aws_region           = var.aws_region

  tags = var.tags

  depends_on = [module.organization]
}
