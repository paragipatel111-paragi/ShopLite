variable "project" {
  type    = string
  default = "shoplite"
}
variable "env" { type = string }
variable "owner" {
  type    = string
  default = "devops"
}
variable "vpc_cidr" { type = string }
variable "public_subnet_cidrs" { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "azs" { type = list(string) }
variable "single_nat_gateway" { type = bool }
variable "kubernetes_version" {
  type    = string
  default = "1.33"
}
variable "node_instance_types" { type = list(string) }
variable "node_desired_size" { type = number }
variable "node_min_size" { type = number }
variable "node_max_size" { type = number }
variable "db_instance_class" { type = string }
variable "db_allocated_storage" { type = number }
variable "db_name" {
  type    = string
  default = "orders"
}
variable "db_username" {
  type    = string
  default = "ordersadmin"
}
variable "namespace" {
  type    = string
  default = "default"
}
variable "service_account_name" {
  type    = string
  default = "orders-api"
}
