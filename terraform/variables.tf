variable "asg_ignore_desired_capacity_changes" {
  description = "Whether to ignore desired capacity changes or not"
  type        = bool
  default     = true
}

variable "asg_min_size" {
  description = "Min size for ASG"
  type        = number
  default     = 0

  validation {
    condition     = var.asg_min_size <= var.asg_max_size
    error_message = "asg_min_size cannot be larger than asg_max_size"
  }

  validation {
    condition     = var.asg_min_size <= var.asg_desired_cacpacity
    error_message = "asg_min_size cannot be larger than asg_desired_capacity"
  }
}

variable "asg_max_size" {
  description = "Max size for ASG"
  type        = number
  default     = 0

  validation {
    condition     = var.asg_max_size >= var.asg_desired_cacpacity
    error_message = "asg_max_size cannot be smaller than asg_desired_capacity"
  }
}

variable "asg_desired_cacpacity" {
  description = "Desired capacity for ASG"
  type        = number
  default     = 0
}

variable "asg_instance_size" {
  description = "Instance size to spin up for ASG"
  type        = string
  default     = "t4g.micro"
}

variable "asg_ec2_ami" {
  description = "The EC2 AMI to use for ASG"
  type        = string
}

variable "azs" {
  description = "Availability zones to use"
  type        = list(string)
}

variable "elasticache_subnets" {
  description = "ElastiCache subnet CIDRs to set"
  type        = list(string)
}

variable "elasticache_cluster_mode" {
  description = "Whether to create elasticache in cluster or single mode"
  type        = bool
  default     = false
}

variable "elasticache_node_type" {
  description = "Instance size to spin up for elasticache"
  type        = string
  default     = "cache.t4g.micro"
}

variable "elasticache_engine_version" {
  description = "Elasticache engine version to use"
  type        = string
  default     = "7.1"
}

variable "elasticache_engine" {
  description = "The elasticache engine to use; either redis or memcached"
  type        = string
  default     = "redis"
}

variable "enable_elasticache" {
  description = "Whether to create elasticache resource or not"
  type        = bool
  default     = false
}

variable "enable_vpce" {
  description = "Whether to create VPC endpoint for SSM or not"
  type        = bool
  default     = true
}

variable "enable_ec2_bastion" {
  description = "Whether to create EC2 or not"
  type        = bool
  default     = false
}

variable "intra_subnets" {
  description = "Intra subnet CIDRs to set"
  type        = list(string)
}

variable "name" {
  description = "Prefix for the name of the resources"
  type        = string
}

variable "private_subnets" {
  description = "Private subnet CIDRs to set"
  type        = list(string)
}

variable "vpce_services" {
  description = "List of VPC endpoint services to create"
  type        = list(string)
  default     = []
}

variable "vpc_cidr" {
  description = "VPC CIDR to allocate"
  type        = string
}
