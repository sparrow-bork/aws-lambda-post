# NOTE
# Generating token with IAM to connect to the cluster
# https://github.com/aws-samples/elasticache-iam-auth-demo-app/tree/main

# https://github.com/gazoakley/terraform-aws-session-manager-settings/blob/master/main.tf
resource "aws_ssm_document" "session_manager_prefs" {
  name            = "SSM-SessionManagerRunShell"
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
      runAsDefaultUser   = "ssm-basic"
      idleSessionTimeout = "60" # in minutes; 1-60
      maxSessionDuration = "30" # in minutes; 1-1440
      shellProfile = {
        linux = "pwd;ls" # set of linux commands to run when linux session is started
      }
    }
  })
}

# https://repost.aws/knowledge-center/ec2-systems-manager-vpc-endpoints
resource "aws_vpc_endpoint" "this" {
  for_each = var.enable_vpce ? toset(var.vpce_services) : toset([])

  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
  subnet_ids          = [element(module.vpc.intra_subnets, 0)]
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  security_group_ids  = [module.security_group_vpce_ssm.security_group_id]
}

module "security_group_vpce_ssm" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${var.name}-ssm"
  description = "Security Group for SSM"

  vpc_id = module.vpc.vpc_id
  ingress_with_source_security_group_id = [
    {
      from_port                = 443
      to_port                  = 443
      protocol                 = "tcp"
      description              = "From EC2"
      source_security_group_id = module.security_group_instance.security_group_id
    },
  ]
}
