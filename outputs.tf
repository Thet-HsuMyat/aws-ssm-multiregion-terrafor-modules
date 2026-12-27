output "session_manager_commands" {
  value = {
    singapore = module.singapore.session_manager_commands
    tokyo     = module.tokyo.session_manager_commands
    ireland   = module.ireland.session_manager_commands
    sydney    = module.sydney.session_manager_commands
  }
}

output "cross_region_peerings" {
  value = merge(
    { for k, v in module.tokyo_to_singapore.peering_ids : "tokyo-${k}" => v },
    { for k, v in module.ireland_to_singapore.peering_ids : "ireland-${k}" => v },
    { for k, v in module.sydney_to_singapore.peering_ids : "sydney-${k}" => v },
  )
}
