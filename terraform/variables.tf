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
