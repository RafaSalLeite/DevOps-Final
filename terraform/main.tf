# Recurso gerenciado pelo Terraform: o projeto Cloudflare Pages que
+# receberá os arquivos estáticos publicados posteriormente pelo Wrangler.
+resource "cloudflare_pages_project" "site" {
+  account_id        = var.account_id
+  name              = var.project_name
+  production_branch = var.production_branch
+
+  deployment_configs {
+    production {
+      compatibility_date = var.compatibility_date
+    }
+  }
+}
+
+output "pages_project_name" {
+  description = "Nome do projeto Pages criado/gerenciado pelo Terraform."
+  value       = cloudflare_pages_project.site.name
+}

