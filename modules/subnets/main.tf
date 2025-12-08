resource "aws_subnet" "this" {
  for_each = var.cidrs

  vpc_id                  = var.vpc_id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(
    var.tags,
    {
      # var.tier is "dev-public", "dev-private", "dev-rds" from your module call
      Name = "${var.tier}-${each.key}"
    }
  )
}
