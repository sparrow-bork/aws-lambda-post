variable "name" {}

variable "elasticache_cluster_mode" {
  description = "Whether to create elasticache in cluster or single mode"
  type        = bool
  default     = false
}

variable "enable_elasticache" {
  description = "Whether to create elasticache resource or not"
  type        = bool
  default     = true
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

variable "vpce_services" {
  description = "List of VPC endpoint services to create"
  type        = list(string)
  default     = []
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
