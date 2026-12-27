#############################################################
# 4 regions = the SAME module called 4 times.
#
# Why 4 blocks and not one module with for_each? A module's provider
# can't be chosen dynamically (providers = { aws = aws[each.key] } is
# not allowed), so each region needs its own block.
#############################################################
module "singapore" {
  source    = "./modules/region"
  providers = { aws = aws.singapore }

  name               = "s25-singapore"
  hub_vpc_cidr       = "10.0.0.0/16"
  hub_subnet_cidr    = "10.0.2.0/24"
  ami_id             = "ami-02b19faa781ad6638"
  enable_s3_endpoint = true # the ONLY S3 endpoint; every region downloads the agent here

  spokes = {
    spoke1 = { vpc_cidr = "10.10.0.0/16", subnet_cidr = "10.10.251.0/24" }
    spoke2 = { vpc_cidr = "10.20.0.0/16", subnet_cidr = "10.20.251.0/24" }
  }
}

module "tokyo" {
  source    = "./modules/region"
  providers = { aws = aws.tokyo }

  name            = "s25-tokyo"
  hub_vpc_cidr    = "10.1.0.0/16"
  hub_subnet_cidr = "10.1.2.0/24"
  ami_id          = "ami-01b926c971d0dc1ae"

  spokes = {
    spoke1 = { vpc_cidr = "10.11.0.0/16", subnet_cidr = "10.11.251.0/24" }
    spoke2 = { vpc_cidr = "10.21.0.0/16", subnet_cidr = "10.21.251.0/24" }
    spoke3 = { vpc_cidr = "10.31.0.0/16", subnet_cidr = "10.31.251.0/24" }
  }
}

module "ireland" {
  source    = "./modules/region"
  providers = { aws = aws.ireland }

  name            = "s25-ireland"
  hub_vpc_cidr    = "10.2.0.0/16"
  hub_subnet_cidr = "10.2.2.0/24"
  ami_id          = "ami-01c76717ea57fa939"

  spokes = {
    spoke1 = { vpc_cidr = "10.12.0.0/16", subnet_cidr = "10.12.251.0/24" }
    spoke2 = { vpc_cidr = "10.22.0.0/16", subnet_cidr = "10.22.251.0/24" }
  }
}

module "sydney" {
  source    = "./modules/region"
  providers = { aws = aws.sydney }

  name            = "s25-sydney"
  hub_vpc_cidr    = "10.3.0.0/16"
  hub_subnet_cidr = "10.3.2.0/24"
  ami_id          = "ami-0cc108be030836f2b"

  spokes = {
    spoke1 = { vpc_cidr = "10.13.0.0/16", subnet_cidr = "10.13.251.0/24" }
    spoke2 = { vpc_cidr = "10.23.0.0/16", subnet_cidr = "10.23.251.0/24" }
  }
}
#############################################################
# Remote spokes -> Singapore hub (for the S3 agent download).
# Module outputs replace terraform_remote_state: no state files to
# read, and Terraform works out the order automatically.
#############################################################
module "tokyo_to_singapore" {
  source    = "./modules/remote-spoke-access"
  providers = { aws.spoke = aws.tokyo, aws.hub = aws.singapore }

  name         = "s25-tokyo"
  spoke_region = module.tokyo.region
  spokes       = module.tokyo.spokes
  hub_region   = module.singapore.region
  hub          = module.singapore.hub
  hub_zone_ids = module.singapore.private_hosted_zones
}

module "ireland_to_singapore" {
  source    = "./modules/remote-spoke-access"
  providers = { aws.spoke = aws.ireland, aws.hub = aws.singapore }

  name         = "s25-ireland"
  spoke_region = module.ireland.region
  spokes       = module.ireland.spokes
  hub_region   = module.singapore.region
  hub          = module.singapore.hub
  hub_zone_ids = module.singapore.private_hosted_zones
}

module "sydney_to_singapore" {
  source    = "./modules/remote-spoke-access"
  providers = { aws.spoke = aws.sydney, aws.hub = aws.singapore }

  name         = "s25-sydney"
  spoke_region = module.sydney.region
  spokes       = module.sydney.spokes
  hub_region   = module.singapore.region
  hub          = module.singapore.hub
  hub_zone_ids = module.singapore.private_hosted_zones
}
