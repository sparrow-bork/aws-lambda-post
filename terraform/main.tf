module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "${var.name}-vpc"
  cidr = "10.0.0.0/16"

  azs                 = ["us-east-1a"]
  intra_subnets       = ["10.0.1.0/24"]
  private_subnets     = ["10.0.11.0/24"]
  elasticache_subnets = ["10.0.21.0/24"]
  public_subnets      = ["10.0.31.0/24"]

  create_database_subnet_group  = false
  manage_default_network_acl    = false
  manage_default_route_table    = false
  manage_default_security_group = false

  enable_dns_hostnames = false
  enable_dns_support   = false

  enable_nat_gateway = false
}

# https://registry.terraform.io/modules/terraform-aws-modules/elasticache/aws/latest
# module "elasticache_redis" {
#   source = "terraform-aws-modules/elasticache/aws"

#   cluster_id               = "${var.name}-redis"
#   create_cluster           = true
#   create_replication_group = false

#   engine         = "redis"
#   engine_version = "7.0"
#   node_type      = "cache.t4g.micro"

#   vpc_id                 = module.vpc.vpc_id
#   subnet_ids             = module.vpc.elasticache_subnets
#   num_cache_nodes        = 1
#   az_mode                = "single-az"
#   create_parameter_group = false

#   maintenance_window = "sun:05:00-sun:09:00"
#   apply_immediately  = true


#   security_group_rules = {
#     ingress_vpc = {
#       # Default type is `ingress`
#       # Default port is based on the default engine port
#       description = "VPC traffic"
#       cidr_ipv4   = module.vpc.vpc_cidr_block
#     }
#   }
# }

# https://registry.terraform.io/modules/terraform-aws-modules/lambda/aws/latest
module "lambda_function" {
  source = "terraform-aws-modules/lambda/aws"

  function_name = "${var.name}-lambda"
  description   = "My awesome lambda function"
  handler       = "index.lambda_handler"
  runtime       = "nodejs20.x"

  source_path = "../src/lambda-function"

  memory_size = 128
  timeout     = 3

  architectures            = ["arm64"]
  compatible_architectures = ["arm64"]

  vpc_security_group_ids = [module.vpc.default_security_group_id]
  vpc_subnet_ids         = module.vpc.intra_subnets
  attach_network_policy  = true
}
