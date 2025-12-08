resource "aws_organizations_policy" "this" {
  name        = var.policy_name
  description = var.policy_description
  type        = "SERVICE_CONTROL_POLICY"
  content     = var.policy_content

  tags = merge(
    var.tags,
    {
      Name = var.policy_name
      Type = "ServiceControlPolicy"
    }
  )
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = var.target_ids

  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}
