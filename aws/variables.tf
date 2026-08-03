variable "aws_region" {
  description = "Regiao AWS onde os recursos IAM globais serao geridos (IAM em si e global, mas o provider exige uma regiao)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo usado para nomear recursos IAM (ex: nome do projeto/time)"
  type        = string
}

variable "project_bucket_name" {
  description = "Nome do bucket S3 ao qual o acesso de leitura sera escopado"
  type        = string
}

variable "github_actions_oidc_provider_arn" {
  description = "ARN do provedor OIDC do GitHub Actions ja registrado na conta (aws_iam_openid_connect_provider)"
  type        = string
}

variable "github_repo" {
  description = "Repositorio no formato org/repo autorizado a assumir a role de CI"
  type        = string
}
