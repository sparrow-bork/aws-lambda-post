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

  enable_dns_hostnames = true
  enable_dns_support   = true

  enable_nat_gateway = false

  default_security_group_name = "${var.name}-default-vpc"
}

# https://registry.terraform.io/modules/terraform-aws-modules/lambda/aws/latest
module "lambda_function" {
  source = "terraform-aws-modules/lambda/aws"

  function_name = "${var.name}-lambda"
  description   = "My awesome lambda function"

  handler = "index.handler"
  runtime = "nodejs20.x"

  source_path = "../src/lambda-function"

  memory_size = 128
  timeout     = 3

  architectures            = ["arm64"]
  compatible_architectures = ["arm64"]

  vpc_security_group_ids = [module.security_group_lambda.security_group_id]
  vpc_subnet_ids         = module.vpc.intra_subnets
  attach_network_policy  = true

  environment_variables = merge({
    "AWS_ROLE_ARN" = "123"
    },
    var.enable_elasticache ? {
      "REDIS_CLUSTER_MODE" = var.elasticache_cluster_mode
      "REDIS_HOST"         = var.elasticache_cluster_mode ? module.elasticache_redis.replication_group_primary_endpoint_address : module.elasticache_redis.cluster_cache_nodes[0].address
      "REDIS_USER"         = aws_elasticache_user.this.user_name
      "REDIS_PASSWORD"     = "Password12345678"
      "REDIS_PORT"         = "6379"
    } : {},
  )
}

module "security_group_lambda" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${var.name}-lambda"
  description = "Security Group for Lambda"

  vpc_id = module.vpc.vpc_id

  egress_with_source_security_group_id = [
    {
      from_port                = 6379
      to_port                  = 6379
      protocol                 = "tcp"
      description              = "To ElastiCache Redis"
      source_security_group_id = module.elasticache_redis.security_group_id
    },
  ]
}
