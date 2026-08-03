terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  # Credenciais NUNCA hardcoded aqui. Use variáveis de ambiente
  # (AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY) ou um profile do AWS CLI.
}
