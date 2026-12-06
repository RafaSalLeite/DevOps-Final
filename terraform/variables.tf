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
  description = "Nome do projeto Cloudflare Pages criado e gerenciado pelo Terraform."
}

variable "production_branch" {
  type        = string
  description = "Branch do GitHub usada nas implantações de produção."
  default     = "main"
}

variable "compatibility_date" {
  type        = string
  description = "Data de compatibilidade configurada no Cloudflare Pages."
  default     = "2026-01-01"
}

