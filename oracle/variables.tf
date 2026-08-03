variable "tenancy_ocid" {
  description = "OCID da tenancy OCI"
  type        = string
}

variable "user_ocid" {
  description = "OCID do usuario usado pelo Terraform para autenticar"
  type        = string
}

variable "fingerprint" {
  description = "Fingerprint da chave API do usuario"
  type        = string
}

variable "private_key_path" {
  description = "Caminho local para a chave privada da API (fora do repositorio)"
  type        = string
}

variable "region" {
  description = "Regiao OCI (ex: sa-saopaulo-1)"
  type        = string
  default     = "sa-saopaulo-1"
}

variable "project_name" {
  description = "Prefixo para nomear compartment, dynamic group e policies"
  type        = string
}
