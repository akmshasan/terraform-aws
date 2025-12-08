resource "aws_route_table_association" "this" {
  for_each = var.subnet_ids_by_az

  subnet_id      = each.value
  route_table_id = var.route_table_ids_by_az[each.key]
}
