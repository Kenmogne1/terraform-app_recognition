variable "region" {
  description = "AWS region where all resources will be deployed"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix for naming AWS resources"
  type        = string
  default     = "serverless-photo-recognition"
}

variable "environment" {
  description = "Deployment environment (dev/staging/prod)"
  type        = string
  default     = "dev"
}

variable "lambda_runtime" {
  description = "Runtime for Kotlin Lambda functions"
  type        = string
  default     = "java8.al2"
}
