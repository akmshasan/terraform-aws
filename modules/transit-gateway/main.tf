# Transit Gateway
resource "aws_ec2_transit_gateway" "main" {
  description                     = "Organization Transit Gateway for multi-account VPC connectivity"
  amazon_side_asn                 = var.amazon_side_asn
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"
  auto_accept_shared_attachments  = "enable"

  tags = merge(
    var.tags,
    {
      Name = var.transit_gateway_name
    }
  )
}

# RAM Resource Share for Transit Gateway
resource "aws_ram_resource_share" "transit_gateway" {
  name                      = "transit-gateway-share"
  allow_external_principals = false

  tags = merge(
    var.tags,
    {
      Name = "transit-gateway-share"
    }
  )
}

# Associate Transit Gateway with RAM share
resource "aws_ram_resource_association" "transit_gateway" {
  resource_arn       = aws_ec2_transit_gateway.main.arn
  resource_share_arn = aws_ram_resource_share.transit_gateway.arn
}

# Share with entire organization
resource "aws_ram_principal_association" "organization" {
  principal          = var.organization_arn
  resource_share_arn = aws_ram_resource_share.transit_gateway.arn
}

# Route 53 Private Hosted Zone for internal DNS
resource "aws_route53_zone" "internal" {
  name    = "internal.example.com"
  comment = "Internal DNS zone for organization"

  tags = merge(
    var.tags,
    {
      Name = "internal-dns-zone"
    }
  )
}

# RAM Resource Share for Route 53 Zone
resource "aws_ram_resource_share" "route53_zone" {
  name                      = "route53-internal-zone-share"
  allow_external_principals = false

  tags = merge(
    var.tags,
    {
      Name = "route53-zone-share"
    }
  )
}

resource "aws_ram_resource_association" "route53_zone" {
  resource_arn       = aws_route53_zone.internal.arn
  resource_share_arn = aws_ram_resource_share.route53_zone.arn
}

resource "aws_ram_principal_association" "route53_organization" {
  principal          = var.organization_arn
  resource_share_arn = aws_ram_resource_share.route53_zone.arn
}
