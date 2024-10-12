resource "aws_iam_service_linked_role" "autoscaling" {
  aws_service_name = "autoscaling.amazonaws.com"
  description      = "A service linked role for autoscaling"
  #   custom_suffix    = local.name
}

module "autoscaling" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "~> 8.0.0"

  name            = "${var.name}-asg"
  use_name_prefix = false
  instance_name   = "${var.name}-bastion"

  ignore_desired_capacity_changes = false

  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  desired_capacity          = var.asg_desired_cacpacity
  wait_for_capacity_timeout = 0
  default_instance_warmup   = 300
  health_check_type         = "EC2"
  vpc_zone_identifier       = module.vpc.intra_subnets
  service_linked_role_arn   = aws_iam_service_linked_role.autoscaling.arn

  launch_template_name        = "${var.name}-template"
  launch_template_description = "${var.name} launch template"
  update_default_version      = true

  image_id          = data.aws_ami.amazon_linux.id
  instance_type     = "t4g.micro"
  user_data         = base64encode(local.user_data)
  ebs_optimized     = true
  enable_monitoring = true

  create_iam_instance_profile = true
  iam_role_name               = "${var.name}-bastion"
  iam_role_path               = "/ec2/"
  iam_role_description        = "${var.name} EC2 bastion"
  iam_role_tags = {
    CustomIamRole = "Yes"
  }
  iam_role_policies = {
    # https://docs.aws.amazon.com/systems-manager/latest/userguide/getting-started-add-permissions-to-existing-profile.html
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  security_groups = [module.security_group_instance.security_group_id]
}

module "security_group_instance" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${var.name}-bastion"
  description = "Security Group for EC2 Instance Egress"

  vpc_id = module.vpc.vpc_id

  egress_with_source_security_group_id = [
    {
      from_port                = 443
      to_port                  = 443
      protocol                 = "tcp"
      description              = "To VPC endpoint"
      source_security_group_id = module.security_group_vpce_ssm.security_group_id
    },
    {
      from_port                = 6379
      to_port                  = 6379
      protocol                 = "tcp"
      description              = "To ElastiCache Redis"
      source_security_group_id = module.elasticache_redis.security_group_id
    },
  ]
}
