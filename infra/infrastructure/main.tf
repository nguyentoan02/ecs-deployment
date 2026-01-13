# --- 1. IAM ROLE (Chỉ khai báo 1 lần duy nhất tại đây) ---
resource "aws_iam_role" "ecs_task_role" {
  name = "${var.project_name}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_policy" "secrets_read" {
  name = "${var.project_name}-secrets-read"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["secretsmanager:GetSecretValue"]
      Effect   = "Allow"
      Resource = [module.secrets.secret_arn]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_secrets" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.secrets_read.arn
}

# --- 2. GỌI MODULE ECS ---
module "ecs" {
  source     = "../modules/ecs"

  project    = var.project_name 
  
  subnets    = module.vpc.private_subnets
  sg_id      = module.security_groups.ecs_sg_id
  tg_arn     = module.alb.target_group_arn
  port       = var.container_port
  
  # Truyền ARN trực tiếp từ Resource vừa tạo ở trên
  role_arn   = aws_iam_role.ecs_task_role.arn
  secret_arn = module.secrets.secret_arn
}