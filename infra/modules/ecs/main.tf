resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster"
}

# Log Group để xem lỗi Backend
resource "aws_cloudwatch_log_group" "ecs_log" {
  name              = "/ecs/flexiblejob-backend-task"
  retention_in_days = 7 # FinOps: Tiết kiệm chi phí lưu trữ
}

resource "aws_ecs_task_definition" "app" {
  family                   = "flexiblejob-backend-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = var.role_arn
  task_role_arn            = var.role_arn

  container_definitions = jsonencode([{
    name  = "express-app"
    image = "public.ecr.aws/ecs-sample-image/amazon-ecs-sample:latest" # Image tạm
    portMappings = [{ containerPort = 3200, hostPort = 3200 }]
    
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/flexiblejob-backend-task"
        "awslogs-region"        = "ap-southeast-1"
        "awslogs-stream-prefix" = "ecs"
      }
    }
  }])
}

resource "aws_ecs_service" "main" {
  name            = "${var.project}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnets
    security_groups = [var.sg_id]
  }

  load_balancer {
    target_group_arn = var.tg_arn
    container_name   = "express-app"
    container_port   = 3200
  }

  # Quan trọng: Cho phép GitHub Actions cập nhật mà Terraform không ghi đè lại
  lifecycle {
    ignore_changes = [task_definition]
  }
}