# --- Basic Information Group ---
variable "project_name" {
  type        = string
  description = "Project name (flexiblejob)"
}

variable "environment" {
  type        = string
  description = "Deployment environment (prod/staging)"
}

variable "region" {
  type        = string
  default     = "ap-southeast-1"
}

# --- Networking Group ---
variable "vpc_cidr" {
  type        = string
  description = "VPC IP range"
}

variable "domain_name" {
  type        = string
  description = "Your domain name (flexiblejob.site)"
}

# --- Database Group ---
variable "db_name" {
  type        = string
}

variable "db_user" {
  type        = string
}

variable "db_pass" {
  type        = string
  sensitive   = true # Mark as sensitive to avoid logging
}

# --- ECS App Group ---
variable "container_port" {
  type        = number
}

variable "secret_arn" {
  type        = string
  description = "ARN of Secrets Manager containing environment variables"
}

variable "execution_role_arn" {
  type        = string
  description = "ARN of IAM Role for ECS to run tasks"
}

variable "image_uri" {
  type        = string
  description = "URI of Docker image on ECR"
}