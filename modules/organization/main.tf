# AWS Organization
resource "aws_organizations_organization" "main" {
  count = 1

  aws_service_access_principals = var.aws_service_access_principals
  enabled_policy_types          = var.enabled_policy_types
  feature_set                   = var.organization_feature_set

  lifecycle {
    prevent_destroy = true
  }
}

# Organizational Units
resource "aws_organizations_organizational_unit" "ous" {
  for_each = toset(var.organizational_units)

  name      = each.value
  parent_id = aws_organizations_organization.main[0].roots[0].id

  tags = merge(
    var.tags,
    {
      Name = each.value
      Type = "OrganizationalUnit"
    }
  )
}

# Root Account ID (Management Account)
data "aws_caller_identity" "current" {}

# Locals for easy reference
locals {
  root_account_id = data.aws_caller_identity.current.account_id

  ou_ids = {
    for name, ou in aws_organizations_organizational_unit.ous : name => ou.id
  }
}
