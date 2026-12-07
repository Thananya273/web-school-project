variable "project_name" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "ec2_sg_id" { type = string }
variable "iam_instance_profile" { type = string }
variable "target_group_arn" { type = string }
variable "wordpress_ami_id" { type = string }
variable "db_endpoint" { type = string }
variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_password" {
  type      = string
  sensitive = true
}
