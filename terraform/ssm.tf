# # NOTE
# # Generating token with IAM to connect to the cluster
# # https://github.com/aws-samples/elasticache-iam-auth-demo-app/tree/main

# https://github.com/gazoakley/terraform-aws-session-manager-settings/blob/master/main.tf
resource "aws_ssm_document" "session_manager_prefs" {
  name            = var.name
  document_type   = "Session"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "1.0"
    description   = "Document to hold regional setting for Session Manager"
    sessionType   = "Standard_Stream"
    # https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-schema.html#shell
    inputs = {
      kmsKeyId            = ""
      s3BucketName        = ""
      s3KeyPrefix         = ""
      s3EncryptionEnabled = false

      cloudWatchLogGroupName      = ""
      cloudWatchEncryptionEnabled = false
      cloudWatchStreamingEnabled  = false

      runAsEnabled       = true
      runAsDefaultUser   = "ssm_basic"
      idleSessionTimeout = "60" # in minutes; 1-60
      maxSessionDuration = "30" # in minutes; 1-1440
      shellProfile = {
        linux = "pwd;ls" # set of linux commands to run when linux session is started
      }
    }
  })
}

module "ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.7.0"

  name = "${var.name}-bastion"

  create = false

  ami = null
  # https://docs.aws.amazon.com/systems-manager/latest/userguide/parameter-store-public-parameters-ami.html
  ami_ssm_parameter = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"

  subnet_id              = element(module.vpc.intra_subnets, 0)
  vpc_security_group_ids = [module.security_group_instance.security_group_id]

  create_iam_instance_profile = true
  iam_role_description        = "IAM role for EC2 instance"
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  # https://medium.com/@unruly_mood/aws-ssm-sessions-root-non-root-access-57548268feb0
  user_data_replace_on_change = true
  user_data                   = <<-EOT
    #!/bin/bash
    useradd -m ssm-basic
    passwd -d ssm-basic
    usermod -a -G adm ssm-basic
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
