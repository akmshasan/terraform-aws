resource "aws_route_table" "this" {
  for_each = var.nat_gateways_by_az

  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = each.value
  }

  tags = merge(var.tags, {
    Name = "${var.tags.Name}-${var.tier}-rt-${each.key}"
    Tier = var.tier
  })
}
