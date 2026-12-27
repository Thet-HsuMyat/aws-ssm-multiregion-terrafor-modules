# Peering is not transitive, so EACH remote spoke peers directly with the
# central hub (spoke -> own hub -> central hub would not work).

# 1. Request from the spoke side
resource "aws_vpc_peering_connection" "spoke_to_hub" {
  provider    = aws.spoke
  for_each    = var.spokes
  vpc_id      = each.value.vpc_id
  peer_vpc_id = var.hub.vpc_id
  peer_region = var.hub_region
  auto_accept = false # cross-region: must be accepted on the other side
  tags        = { Name = "${var.name}-${each.key}-to-central-hub" }
}

# 2. Accept on the hub side
resource "aws_vpc_peering_connection_accepter" "hub" {
  provider                  = aws.hub
  for_each                  = var.spokes
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke_to_hub[each.key].id
  auto_accept               = true
  tags                      = { Name = "${var.name}-${each.key}-to-central-hub" }
}

# 3. Routes in both directions
resource "aws_route" "spoke_to_hub" {
  provider                  = aws.spoke
  for_each                  = var.spokes
  route_table_id            = each.value.route_table_id
  destination_cidr_block    = var.hub.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.hub[each.key].id
}

resource "aws_route" "hub_to_spoke" {
  provider                  = aws.hub
  for_each                  = var.spokes
  route_table_id            = var.hub.route_table_id
  destination_cidr_block    = each.value.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.hub[each.key].id
}

# 4. Security groups (an SG can't reference an SG in another region, so use CIDRs)
resource "aws_vpc_security_group_ingress_rule" "hub_from_spoke" {
  provider          = aws.hub
  for_each          = var.spokes
  security_group_id = var.hub.endpoints_sg_id
  cidr_ipv4         = each.value.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from ${var.name}-${each.key}"
}

resource "aws_vpc_security_group_egress_rule" "spoke_to_hub" {
  provider          = aws.spoke
  for_each          = var.spokes
  security_group_id = each.value.sg_id
  cidr_ipv4         = var.hub.vpc_cidr
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS to central hub endpoints"
}

# 5. DNS: associate the central zones (default: s3 only) with each remote spoke
locals {
  zone_pairs = {
    for pair in setproduct(keys(var.spokes), var.shared_zones) :
    "${pair[0]}-${pair[1]}" => { spoke = pair[0], zone = pair[1] }
  }
}

resource "aws_route53_zone_association" "spoke" {
  provider   = aws.hub
  for_each   = local.zone_pairs
  zone_id    = var.hub_zone_ids[each.value.zone]
  vpc_id     = var.spokes[each.value.spoke].vpc_id
  vpc_region = var.spoke_region
}
