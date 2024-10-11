# https://registry.terraform.io/modules/terraform-aws-modules/elasticache/aws/latest
# https://docs.aws.amazon.com/AmazonElastiCache/latest/red-ug/Clusters.RBAC.html#:~:text=To%20specify%20permissions%20to%20an,are%20applied%20on%20the%20user.
module "elasticache_redis" {
  source = "terraform-aws-modules/elasticache/aws"

  cluster_id               = "${var.name}-redis"
  replication_group_id     = var.elasticache_cluster_mode ? "${var.name}-redis" : null
  create_cluster           = var.enable_elasticache
  cluster_mode_enabled     = var.elasticache_cluster_mode
  create_replication_group = var.elasticache_cluster_mode

  engine         = "redis"
  engine_version = "7.1"
  node_type      = "cache.t4g.micro"

  user_group_ids = [aws_elasticache_user_group.this.user_group_id]

  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.elasticache_subnets
  create_subnet_group        = false
  subnet_group_name          = "${var.name}-vpc"
  num_cache_nodes            = 1
  num_node_groups            = var.elasticache_cluster_mode ? 1 : null
  replicas_per_node_group    = var.elasticache_cluster_mode ? 1 : null
  automatic_failover_enabled = false
  multi_az_enabled           = false
  az_mode                    = "single-az"
  transit_encryption_enabled = var.elasticache_cluster_mode
  create_parameter_group     = false
  parameter_group_name       = aws_elasticache_parameter_group.this.id

  maintenance_window = "sun:05:00-sun:09:00"
  apply_immediately  = true

  security_group_rules = {
    ingress_vpc = {
      # Default type is `ingress`
      # Default port is based on the default engine port
      description = "VPC traffic"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
    ec2_bastion = {
      description                  = "From EC2"
      referenced_security_group_id = module.security_group_instance.security_group_id
    }
    lambda = {
      description                  = "From Lambda"
      referenced_security_group_id = module.security_group_lambda.security_group_id
    }
  }
}

resource "aws_elasticache_parameter_group" "this" {
  name   = "tf-redis-params"
  family = "redis7"

  parameter {
    name  = "timeout"
    value = "900"
  }
}

resource "aws_elasticache_user_group" "this" {
  engine        = "REDIS"
  user_group_id = "tftestgroupid"
  user_ids = [
    "default",
    aws_elasticache_user.this.user_id,
  ]
}

resource "aws_elasticache_user" "this" {
  user_id       = "tftestuserid"
  user_name     = "tftestusername"
  access_string = "on ~* +@all"
  engine        = "REDIS"

  authentication_mode {
    type      = "password"
    passwords = ["Password12345678"]
  }
}
