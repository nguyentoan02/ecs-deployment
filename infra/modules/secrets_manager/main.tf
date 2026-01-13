resource "aws_secretsmanager_secret" "db_secrets" {
  name        = "${var.project}/${var.env}/db-secrets"
  description = "Restore db secret ${var.project}"
  recovery_window_in_days = 0 
}

