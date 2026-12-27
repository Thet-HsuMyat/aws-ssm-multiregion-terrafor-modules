variable "name" {
  description = "Prefix for names, e.g. s27-tokyo"
  type        = string
}

variable "spoke_region" {
  type = string
}

variable "spokes" {
  description = "The spokes output of a region module"
  type = map(object({
    vpc_id         = string
    vpc_cidr       = string
    route_table_id = string
    sg_id          = string
  }))
}

variable "hub_region" {
  type = string
}

variable "hub" {
  description = "The hub output of the central region module"
  type = object({
    vpc_id          = string
    vpc_cidr        = string
    route_table_id  = string
    endpoints_sg_id = string
  })
}

variable "hub_zone_ids" {
  description = "The private_hosted_zones output of the central region module"
  type        = map(string)
}

variable "shared_zones" {
  description = "Which central zones the remote spokes need. Only s3: SSM traffic stays in the spoke's own region."
  type        = list(string)
  default     = ["s3"]
}
