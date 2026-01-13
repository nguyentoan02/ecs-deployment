variable "project" {
  type        = string
  description = "Tên dự án TutorMatch"
}

variable "subnets"    { type = list(string) }
variable "sg_id"      { type = string }
variable "tg_arn"     { type = string }
variable "port"       { type = number }
variable "role_arn"   { type = string }
variable "secret_arn" { type = string }