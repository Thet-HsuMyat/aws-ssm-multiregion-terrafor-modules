terraform {
  backend "s3" {
    bucket       = "pov-tfstate-672718425217"
    key          = "s25-ssm-multiregion/terraform.tfstate" # path inside the bucket
    region       = "ap-southeast-1"                        # region of the BUCKET
    encrypt      = true
    use_lockfile = true # S3 native locking (no DynamoDB needed)
  }
}
