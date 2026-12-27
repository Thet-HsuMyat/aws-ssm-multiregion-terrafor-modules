output "region" {
  value = local.region
}

# Everything another module needs to connect to this hub
output "hub" {
  value = {
    vpc_id          = aws_vpc.hub.id
    vpc_cidr        = aws_vpc.hub.cidr_block
    route_table_id  = aws_route_table.hub.id
    endpoints_sg_id = aws_security_group.hub_endpoints.id
  }
}

output "private_hosted_zones" {
  description = "service => zone id, e.g. { s3 = Z0123... }"
  value       = { for k, z in aws_route53_zone.endpoint : k => z.zone_id }
}

output "spokes" {
  value = {
    for k, v in aws_vpc.spoke : k => {
      vpc_id         = v.id
      vpc_cidr       = v.cidr_block
      route_table_id = aws_route_table.spoke[k].id
      sg_id          = aws_security_group.spoke[k].id
    }
  }
}

output "session_manager_commands" {
  value = {
    for k, i in aws_instance.spoke :
    k => "aws ssm start-session --region ${local.region} --target ${i.id}"
  }
}
