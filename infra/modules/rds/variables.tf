variable "project" { type = string }

variable "subnets" {
  type        = list(string)
  description = "List Id private subnet"
}

variable "sg_id" {
  type        = string
  description = "Security Group ID for RDS"
}

variable "db_name" { type = string }
variable "user"    { type = string }
variable "pass"    { type = string }