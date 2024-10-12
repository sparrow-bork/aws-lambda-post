data "aws_region" "current" {}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name = "name"

    values = [
      #   "amzn2-ami-hvm-*-x86_64-gp2",
      "al2023-ami-2023.5.20241001.1-kernel-6.1-arm64",
    ]
  }
}
