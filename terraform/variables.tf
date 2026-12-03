variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "account_id" {
  type      = string
  sensitive = true
}

variable "project_name" {
  type        = string
  description = "Nome do projeto Pages já criado ou a ser administrado."
}

