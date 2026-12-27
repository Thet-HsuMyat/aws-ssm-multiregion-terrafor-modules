# One private hosted zone per endpoint: <service>.<region>.amazonaws.com -> endpoint IP
data "aws_network_interface" "hub_endpoint" {
  for_each = aws_vpc_endpoint.hub
  id       = tolist(each.value.network_interface_ids)[0]
}

resource "aws_route53_zone" "endpoint" {
  for_each = toset(local.endpoint_services)
  name     = "${each.value}.${local.region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.hub.id
  }

  # Spokes (and remote spokes in other regions) are added with
  # aws_route53_zone_association; don't let this block remove them.
  lifecycle {
    ignore_changes = [vpc]
  }

  tags = { Name = "${var.name}-${each.value}-phz" }
}

resource "aws_route53_record" "endpoint" {
  for_each = toset(local.endpoint_services)
  zone_id  = aws_route53_zone.endpoint[each.value].zone_id
  name     = "${each.value}.${local.region}.amazonaws.com"
  type     = "A"
  ttl      = 60
  records  = [data.aws_network_interface.hub_endpoint[each.value].private_ip]
}

# Every (spoke, zone) pair, e.g. "spoke1-ssm", "spoke2-s3"
locals {
  spoke_zone_pairs = {
    for pair in setproduct(keys(var.spokes), local.endpoint_services) :
    "${pair[0]}-${pair[1]}" => { spoke = pair[0], service = pair[1] }
  }
}

resource "aws_route53_zone_association" "spoke" {
  for_each = local.spoke_zone_pairs
  zone_id  = aws_route53_zone.endpoint[each.value.service].zone_id
  vpc_id   = aws_vpc.spoke[each.value.spoke].id
}
