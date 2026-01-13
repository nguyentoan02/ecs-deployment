variable "project"         { type = string }
variable "vpc_id"          { type = string }
variable "public_subnets"  { type = list(string) }
variable "sg_id"           { type = string }
variable "certificate_arn" { type = string }
variable "port"            { type = number }