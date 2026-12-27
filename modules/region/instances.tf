# One instance per spoke. user_data installs the SSM agent from S3.
resource "aws_instance" "spoke" {
  for_each               = var.spokes
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.spoke[each.key].id
  iam_instance_profile   = aws_iam_instance_profile.ssm.name
  vpc_security_group_ids = [aws_security_group.spoke[each.key].id]

  user_data = templatefile("${path.module}/templates/install-ssm-agent.sh.tftpl", {
    s3_region = var.agent_download_region
  })
  user_data_replace_on_change = true

  # user_data runs once at first boot: build the network path first.
  depends_on = [
    aws_iam_role_policy_attachment.ssm_core,
    aws_route.spoke_to_hub,
    aws_route.hub_to_spoke,
    aws_route53_zone_association.spoke,
    aws_route53_record.endpoint,
    aws_vpc_security_group_ingress_rule.hub_from_spoke,
  ]

  tags = { Name = "${var.name}-${each.key}-instance" }
}
