# https://registry.terraform.io/modules/terraform-aws-modules/elasticache/aws/latest
module "elasticache_redis" {
  source = "terraform-aws-modules/elasticache/aws"

  cluster_id               = "${var.name}-redis"
  create_cluster           = true
  create_replication_group = false

  engine         = "redis"
  engine_version = "7.1"
  node_type      = "cache.t4g.micro"

  user_group_ids = [aws_elasticache_user_group.this.user_group_id]

  vpc_id                 = module.vpc.vpc_id
  subnet_ids             = module.vpc.elasticache_subnets
  num_cache_nodes        = 1
  az_mode                = "single-az"
  create_parameter_group = false

  maintenance_window = "sun:05:00-sun:09:00"
  apply_immediately  = true

  security_group_rules = {
    ingress_vpc = {
      # Default type is `ingress`
      # Default port is based on the default engine port
      description = "VPC traffic"
      cidr_ipv4   = module.vpc.vpc_cidr_block
    }
  }
}

resource "aws_elasticache_user_group" "this" {
  engine        = "REDIS"
  user_group_id = "tftestgroupid"
  user_ids = [
    "default",
    aws_elasticache_user.this.user_id,
  ]

  lifecycle {
    ignore_changes = [user_ids]
  }
}

resource "aws_elasticache_user" "this" {
  user_id       = "tftestuserid"
  user_name     = "tftestusername"
  access_string = "on ~* +@all"
  engine        = "REDIS"

  authentication_mode {
    type      = "password"
    passwords = ["password1234567!"]
  }
}
