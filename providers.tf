# Providers are configured ONLY in the root, then passed into modules.
locals {
  tags = {
    Project   = "pov-s25-ssm-multiregion-modules"
    ManagedBy = "terraform"
  }
}

provider "aws" {
  alias  = "singapore"
  region = "ap-southeast-1"
  default_tags { tags = local.tags }
}

provider "aws" {
  alias  = "tokyo"
  region = "ap-northeast-1"
  default_tags { tags = local.tags }
}

provider "aws" {
  alias  = "ireland"
  region = "eu-west-1"
  default_tags { tags = local.tags }
}

provider "aws" {
  alias  = "sydney"
  region = "ap-southeast-2"
  default_tags { tags = local.tags }
}