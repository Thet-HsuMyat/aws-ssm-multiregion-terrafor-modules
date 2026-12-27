
# ==================================
# sydney AMI
# ==================================

source "amazon-ebs" "sydney" {
  ami_name      = "${var.owner}-sydney-fakeservice-{{timestamp}}"
  region        = var.aws_sydney_region
  instance_type = var.aws_instance_type

  tags = {
    Name    = "${var.owner}-sydney-fakeservice"
    Service = "sydney"
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"]
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.sydney"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable --now docker",
      "sudo docker pull nicholasjackson/fake-service:v0.23.1",
      "sudo docker run -d --name sydney-service --restart unless-stopped -p 9003:9003 -e NAME=sydney -e LISTEN_ADDR=0.0.0.0:9003 nicholasjackson/fake-service:v0.23.1",
      "sudo snap remove amazon-ssm-agent || true",
      "sudo apt-get purge -y amazon-ssm-agent || true"
    ]
  }
}