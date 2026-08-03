terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
  # Autentique via `gcloud auth application-default login` (dev)
  # ou GOOGLE_APPLICATION_CREDENTIALS apontando pra uma service account
  # de Terraform com permissao minima de gerenciar IAM - nunca a chave
  # da service account default do projeto.
}
