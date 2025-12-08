resource "aws_organizations_account" "this" {
  name      = var.account_name
  email     = var.email
  parent_id = var.organizational_unit_id
  role_name = var.role_name

  close_on_deletion = var.close_on_deletion

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}
