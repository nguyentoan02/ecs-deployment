output "alb_dns_name" { value = module.alb.dns_name }

output "execution_role_arn" { 
  value = aws_iam_role.ecs_task_role.arn
  description = "Dán vào GitHub Secret: EXECUTION_ROLE_ARN"
}

output "database_secret_arn" { 
  value = module.secrets.secret_arn 
  description = "Dán vào GitHub Secret: DATABASE_SECRET_ARN"
}