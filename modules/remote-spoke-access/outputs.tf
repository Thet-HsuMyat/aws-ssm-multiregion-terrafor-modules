output "peering_ids" {
  value = { for k, p in aws_vpc_peering_connection.spoke_to_hub : k => p.id }
}
