#------------- Hub endpoint SG: HTTPS in from each spoke -------------
resource "aws_security_group" "hub_endpoints" {
  name        = "${var.name}-hub-endpoints-sg"
  description = "Interface endpoints - HTTPS from spoke VPCs"
  vpc_id      = aws_vpc.hub.id
  tags        = { Name = "${var.name}-hub-endpoints-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "hub_from_spoke" {
  for_each          = var.spokes
  security_group_id = aws_security_group.hub_endpoints.id
  cidr_ipv4         = each.value.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from ${each.key}"
}

#------------ Spoke instance SGs: HTTPS out to the hub only ------------
resource "aws_security_group" "spoke" {
  for_each    = var.spokes
  name        = "${var.name}-${each.key}-instance-sg"
  description = "${each.key} instance - HTTPS to hub endpoints"
  vpc_id      = aws_vpc.spoke[each.key].id
  tags        = { Name = "${var.name}-${each.key}-instance-sg" }
}

resource "aws_vpc_security_group_egress_rule" "spoke_to_hub" {
  for_each          = var.spokes
  security_group_id = aws_security_group.spoke[each.key].id
  cidr_ipv4         = var.hub_vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS to hub interface endpoints"
}
