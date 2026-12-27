# The region comes from the provider the root passed in, so the module
# needs no "region" variable.
data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  region = data.aws_region.current.region
  az     = data.aws_availability_zones.available.names[0]
}

#------------------------------ Hub ------------------------------
resource "aws_vpc" "hub" {
  cidr_block           = var.hub_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name}-hub-vpc" }
}

resource "aws_subnet" "hub" {
  vpc_id            = aws_vpc.hub.id
  cidr_block        = var.hub_subnet_cidr
  availability_zone = local.az
  tags              = { Name = "${var.name}-hub-private-subnet" }
}

resource "aws_route_table" "hub" {
  vpc_id = aws_vpc.hub.id
  tags   = { Name = "${var.name}-hub-private-rtb" }
}

resource "aws_route_table_association" "hub" {
  subnet_id      = aws_subnet.hub.id
  route_table_id = aws_route_table.hub.id
}

#----------------------------- Spokes -----------------------------
# for_each over var.spokes replaces the copied spoke1_* / spoke2_* blocks.
# Addresses become aws_vpc.spoke["spoke1"], aws_vpc.spoke["spoke2"], ...
resource "aws_vpc" "spoke" {
  for_each             = var.spokes
  cidr_block           = each.value.vpc_cidr
  enable_dns_support   = true # required for private hosted zones
  enable_dns_hostnames = true
  tags                 = { Name = "${var.name}-${each.key}-vpc" }
}

resource "aws_subnet" "spoke" {
  for_each          = var.spokes
  vpc_id            = aws_vpc.spoke[each.key].id
  cidr_block        = each.value.subnet_cidr
  availability_zone = local.az
  tags              = { Name = "${var.name}-${each.key}-private-subnet" }
}

resource "aws_route_table" "spoke" {
  for_each = var.spokes
  vpc_id   = aws_vpc.spoke[each.key].id
  tags     = { Name = "${var.name}-${each.key}-private-rtb" }
}

resource "aws_route_table_association" "spoke" {
  for_each       = var.spokes
  subnet_id      = aws_subnet.spoke[each.key].id
  route_table_id = aws_route_table.spoke[each.key].id
}

#------------------- Peering: each spoke <-> hub -------------------
resource "aws_vpc_peering_connection" "spoke_to_hub" {
  for_each    = var.spokes
  vpc_id      = aws_vpc.spoke[each.key].id
  peer_vpc_id = aws_vpc.hub.id
  auto_accept = true
  tags        = { Name = "${var.name}-${each.key}-to-hub" }
}

resource "aws_route" "spoke_to_hub" {
  for_each                  = var.spokes
  route_table_id            = aws_route_table.spoke[each.key].id
  destination_cidr_block    = var.hub_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke_to_hub[each.key].id
}

resource "aws_route" "hub_to_spoke" {
  for_each                  = var.spokes
  route_table_id            = aws_route_table.hub.id
  destination_cidr_block    = each.value.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke_to_hub[each.key].id
}
