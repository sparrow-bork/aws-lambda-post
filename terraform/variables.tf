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
