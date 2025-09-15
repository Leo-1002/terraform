# variables.tf

variable "aws_region" {
  description = "AWS 区域（应该使用区域代码，如 ap-northeast-1，而不是可用区 ap-northeast-1c）"
  type        = string
  default     = "ap-northeast-1"  # 已修正为有效的区域代码
}

variable "aws_access_key" {
  description = "AWS Access Key"
  type        = string
  sensitive   = true  # 标记为敏感信息（Terraform 不会打印到日志）
}

variable "aws_secret_key" {
  description = "AWS Secret Key"
  type        = string
  sensitive   = true
}

variable "instance_type" {
  description = "EC2 实例类型（如 t3.medium）"
  type        = string
  default     = "t3.medium"  # 默认 2C4G（可调整为 t3.small/t3.large 等）
}

variable "vpc_cidr" {
  description = "VPC 的 CIDR 块（如 10.0.0.0/16）"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "公有子网的 CIDR 块（如 10.0.1.0/24）"
  type        = string
  default     = "10.0.1.0/24"
}

variable "key_pair_name" {
  description = "用于登录EC2实例的密钥对名称"
  type        = string
  default     = "yuan2"
}
