# Original demo bucket output
output "bucket_name" {
  description = "Demo S3 bucket name"
  value       = aws_s3_bucket.demo.bucket
}

# VPC Infrastructure outputs
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

# Application infrastructure outputs
output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "load_balancer_dns" {
  description = "Application Load Balancer DNS name"
  value       = aws_lb.main.dns_name
}

output "load_balancer_arn" {
  description = "Application Load Balancer ARN"
  value       = aws_lb.main.arn
}

# Database outputs
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.main.port
}

# Storage outputs
output "app_storage_bucket" {
  description = "Application storage S3 bucket name"
  value       = aws_s3_bucket.app_storage.bucket
}

output "app_storage_bucket_arn" {
  description = "Application storage S3 bucket ARN"
  value       = aws_s3_bucket.app_storage.arn
}

# Security outputs
output "web_security_group_id" {
  description = "Web security group ID"
  value       = aws_security_group.web.id
}

output "database_security_group_id" {
  description = "Database security group ID"
  value       = aws_security_group.database.id
}

# CloudWatch outputs
output "cloudwatch_log_group" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.app.name
}

# Infrastructure summary
# CodePipeline outputs
output "codepipeline_name" {
  description = "CodePipeline name"
  value       = aws_codepipeline.main.name
}

output "codepipeline_url" {
  description = "CodePipeline console URL"
  value       = "https://console.aws.amazon.com/codesuite/codepipeline/pipelines/${aws_codepipeline.main.name}/view"
}

output "codebuild_plan_project" {
  description = "CodeBuild plan project name"
  value       = aws_codebuild_project.terraform_plan.name
}

output "codebuild_apply_project" {
  description = "CodeBuild apply project name"
  value       = aws_codebuild_project.terraform_apply.name
}

output "pipeline_artifacts_bucket" {
  description = "Pipeline artifacts S3 bucket"
  value       = aws_s3_bucket.codepipeline_artifacts.bucket
}

output "infrastructure_summary" {
  description = "Summary of deployed infrastructure"
  value = {
    project_name = var.project_name
    environment  = var.environment
    region      = var.region
    vpc_id      = aws_vpc.main.id
    subnets = {
      public  = length(aws_subnet.public)
      private = length(aws_subnet.private)
    }
    services = {
      ecs_cluster    = aws_ecs_cluster.main.name
      load_balancer  = aws_lb.main.dns_name
      database      = aws_db_instance.main.identifier
      storage       = aws_s3_bucket.app_storage.bucket
    }
    pipeline = {
      name = aws_codepipeline.main.name
      url  = "https://console.aws.amazon.com/codesuite/codepipeline/pipelines/${aws_codepipeline.main.name}/view"
    }
  }
}
