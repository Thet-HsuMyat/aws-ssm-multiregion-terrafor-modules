# private_dns_enabled = false: AWS-managed DNS only works inside the hub VPC.
# dns.tf creates our own private hosted zones and associates them with every spoke.
locals {
  endpoint_services = concat(
    ["ssm", "ssmmessages", "ec2messages"],
    var.enable_s3_endpoint ? ["s3"] : []
  )
}

resource "aws_vpc_endpoint" "hub" {
  for_each            = toset(local.endpoint_services)
  vpc_id              = aws_vpc.hub.id
  service_name        = "com.amazonaws.${local.region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.hub.id]
  security_group_ids  = [aws_security_group.hub_endpoints.id]
  private_dns_enabled = false
  tags                = { Name = "${var.name}-hub-${each.value}-endpoint" }
}
