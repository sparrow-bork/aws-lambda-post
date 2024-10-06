# # NOTE
# # Generating token with IAM to connect to the cluster
# # https://github.com/aws-samples/elasticache-iam-auth-demo-app/tree/main

# # https://github.com/bridgecrewio/terraform-aws-session-manager/blob/master/example/examplea/module.ssm.tf
# module "ssm" {
#   source  = "bridgecrewio/session-manager/aws"
#   version = "~> 0.4.0"

#   bucket_name              = "logs_ssm_session_haz"
#   access_log_bucket_name   = "logs_ssm_access_haz"
#   enable_log_to_s3         = true
#   enable_log_to_cloudwatch = false

#   linux_shell_profile = "date"
# }

# module "ec2" {
#   source  = "terraform-aws-modules/ec2-instance/aws"
#   version = "~> 5.7.0"

#   name = "${var.name}-bastion"

#   create = false

#   ami = null
#   # https://docs.aws.amazon.com/systems-manager/latest/userguide/parameter-store-public-parameters-ami.html
#   ami_ssm_parameter = "/aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2"

#   subnet_id              = element(module.vpc.intra_subnets, 0)
#   vpc_security_group_ids = [module.security_group_instance.security_group_id]

#   create_iam_instance_profile = true
#   iam_role_description        = "IAM role for EC2 instance"
#   iam_role_policies = {
#     AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
#   }
# }

# module "security_group_instance" {
#   source  = "terraform-aws-modules/security-group/aws"
#   version = "~> 5.0"

#   name        = "${var.name}-bastion"
#   description = "Security Group for EC2 Instance Egress"

#   vpc_id       = module.vpc.vpc_id
#   egress_rules = ["https-443-tcp"]
# }
