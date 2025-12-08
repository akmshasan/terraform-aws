# 1 EIP per AZ
resource "aws_eip" "this" {
  for_each = var.public_subnets_by_az

  domain = "vpc"

  tags = merge(var.tags, {
    Name = "${var.tags.Name}-nat-eip-${each.key}"
  })
}

# 1 NATGW per AZ (in that AZ's public subnet)
resource "aws_nat_gateway" "this" {
  for_each = var.public_subnets_by_az

  allocation_id = aws_eip.this[each.key].id
  subnet_id     = each.value

  tags = merge(var.tags, {
    Name = "${var.tags.Name}-nat-${each.key}"
  })
}
