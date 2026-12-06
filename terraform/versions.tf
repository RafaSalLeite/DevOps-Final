terraform {
  required_version = ">= 1.6.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }

  # Os dados do backend S3/R2 são fornecidos pelo Jenkins no terraform init.
  # Nenhuma credencial é versionada neste repositório.
  backend "s3" {}
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

