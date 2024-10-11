# https://registry.terraform.io/modules/terraform-aws-modules/ec2-instance/aws/latest?tab=inputs
module "ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.7.0"

  name = "${var.name}-bastion"

  create = false

  instance_type = "t4g.micro"
  ami           = "ami-0621e09dc8263acc3"
  # https://docs.aws.amazon.com/systems-manager/latest/userguide/parameter-store-public-parameters-ami.html
  #   ami_ssm_parameter = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"

  subnet_id              = element(module.vpc.intra_subnets, 0)
  vpc_security_group_ids = [module.security_group_instance.security_group_id]

  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  # https://medium.com/@unruly_mood/aws-ssm-sessions-root-non-root-access-57548268feb0
  # https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-getting-started-ssm-user-permissions.html
  user_data_replace_on_change = true
  user_data                   = <<-EOT
    #!/bin/bash
    useradd -m ssm-basic
    passwd -d ssm-basic
    usermod -a -G adm ssm-basic
    echo "#User rules for ssm-user" > /etc/sudoers.d/ssm-agent-users
  EOT
}

module "security_group_instance" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${var.name}-bastion"
  description = "Security Group for EC2 Instance Egress"

  vpc_id       = module.vpc.vpc_id
  egress_rules = ["https-443-tcp"]
}
