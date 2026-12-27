variable "name" {
  description = "Short name used in every resource name"
  type        = string
}

variable "hub_vpc_cidr" {
  type = string
}

variable "hub_subnet_cidr" {
  type = string
}

variable "spokes" {
  description = "Spoke VPCs in this region. Add an entry to add a spoke; no code changes needed."
  type = map(object({
    vpc_cidr    = string
    subnet_cidr = string
  }))
}

variable "ami_id" {
  description = "Packer AMI (SSM agent removed). AMIs are regional."
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "enable_s3_endpoint" {
  description = "Create the S3 interface endpoint + zone in this hub (only the central region)"
  type        = bool
  default     = false
}

variable "agent_download_region" {
  description = "Region of the amazon-ssm-<region> bucket that user_data downloads the agent from"
  type        = string
  default     = "ap-southeast-1"
}
