# main.tf
terraform {
  required_version = ">= 1.0"  # 要求 Terraform 版本 ≥1.0
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"  # 使用 AWS Provider 5.x 版本（兼容新特性）
    }
  }
}

