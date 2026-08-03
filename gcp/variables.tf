variable "gcp_project_id" {
  description = "ID do projeto GCP (ex: meu-projeto-123456) - use um projeto de teste"
  type        = string
}

variable "gcp_region" {
  description = "Regiao padrao do GCP"
  type        = string
  default     = "us-central1"
}

variable "project_name" {
  description = "Prefixo para nomear recursos IAM"
  type        = string
}

variable "grant_temporary_debug_access" {
  description = "Se true, concede acesso temporario de debug (com expiracao) a um usuario"
  type        = bool
  default     = false
}

variable "debug_access_user_email" {
  description = "E-mail do usuario que recebe acesso temporario de debug"
  type        = string
  default     = ""
}

variable "debug_access_expiry" {
  description = "Timestamp RFC3339 em que o acesso temporario expira (ex: 2026-08-01T00:00:00Z)"
  type        = string
  default     = "2026-12-31T23:59:59Z"
}
