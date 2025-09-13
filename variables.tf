variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "The name of the S3 bucket to create"
  type        = string
  default     = "ankit-demo-terraform-bucket-unique-12345"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "s3-native-test"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "testdb"
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "password123"
  sensitive   = true
}

variable "enable_rds" {
  description = "Enable RDS instance creation"
  type        = bool
  default     = true
}

variable "instance_count" {
  description = "Number of EC2 instances for load testing"
  type        = number
  default     = 2
}

# GitHub Configuration for CodePipeline
variable "github_owner" {
  description = "GitHub repository owner/organization"
  type        = string
  default     = "ankitkanojia786"
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = "terraform-s3-native-locking"
}

variable "github_branch" {
  description = "GitHub branch to track"
  type        = string
  default     = "main"
}

variable "github_token" {
  description = "GitHub personal access token (not needed for manual triggers)"
  type        = string
  sensitive   = true
  default     = "not-required-for-manual-triggers"
}

