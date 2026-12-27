# This module works in TWO regions at once, so it asks for two providers:
#   aws.spoke = the region of the remote spokes (Tokyo or Ireland)
#   aws.hub   = the region of the central hub (Singapore)
terraform {
  required_version = ">= 1.12"
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 6.0.0"
      configuration_aliases = [aws.spoke, aws.hub]
    }
  }
}
