resource "cloudflare_pages_project" "site" {
  account_id        = var.account_id
  name              = var.project_name
  production_branch = "main"
}

output "pages_project_name" {
  value = cloudflare_pages_project.site.name
}

