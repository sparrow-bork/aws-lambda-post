packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.8"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

source "amazon-ebs" "this" {
  ami_name      = "hazmei-aml2"
  instance_type = "t4g.micro"
  region        = "us-east-1"
  source_ami    = "ami-05f16f3539e999b77"
  ssh_username  = "ec2-user"
}

build {
  name = "aml2-redis-cli"
  sources = [
    "source.amazon-ebs.this"
  ]

  provisioner "shell" {
    environment_vars = []
    inline = [
      "echo Installing Session Manager plugin",
      "sudo yum install -y https://s3.amazonaws.com/session-manager-downloads/plugin/latest/linux_arm64/session-manager-plugin.rpm",
      "session-manager-plugin",
      "echo Installing redis",
      "sudo amazon-linux-extras install -y redis6",
      "redis-cli --version",
    ]
  }
}

