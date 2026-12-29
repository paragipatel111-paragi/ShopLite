variable "name" { type = string }
variable "db_endpoint" { type = string }
variable "db_port" { type = number }
variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_password" {
  type      = string
  sensitive = true
}
variable "oidc_issuer_url" { type = string }
variable "namespace" { type = string }
variable "service_account_name" { type = string }
variable "tags" { type = map(string) }
