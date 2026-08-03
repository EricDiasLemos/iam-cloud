##############################################
# 1. Papel customizado - nunca usar "roles/owner"
#    ou "roles/editor" (papeis primitivos, amplos demais)
##############################################
resource "google_project_iam_custom_role" "log_viewer_scoped" {
  role_id     = "logViewerScoped"
  title       = "Log Viewer Escopado (${var.project_name})"
  description = "Permite apenas ler logs - sem escrever, sem gerenciar outros recursos"
  permissions = [
    "logging.logEntries.list",
    "logging.logs.list",
    "logging.logServices.list",
  ]
}

##############################################
# 2. Service Account dedicada (NUNCA use a
#    "default compute service account" com Editor)
##############################################
resource "google_service_account" "monitoring_sa" {
  account_id   = "${var.project_name}-monitoring-sa"
  display_name = "Service Account de Monitoramento - escopo minimo"
}

##############################################
# 3. Binding do papel customizado a service account,
#    escopado ao projeto (nao a organizacao inteira)
##############################################
resource "google_project_iam_member" "monitoring_sa_binding" {
  project = var.gcp_project_id
  role    = google_project_iam_custom_role.log_viewer_scoped.id
  member  = "serviceAccount:${google_service_account.monitoring_sa.email}"
}

##############################################
# 4. IAM Condition - acesso condicionado (ex: so
#    enquanto o recurso tiver uma tag/label especifica,
#    ou so ate uma data - util para acesso temporario)
##############################################
resource "google_project_iam_member" "temporary_debug_access" {
  count   = var.grant_temporary_debug_access ? 1 : 0
  project = var.gcp_project_id
  role    = "roles/logging.viewer"
  member  = "user:${var.debug_access_user_email}"

  condition {
    title       = "acesso-temporario-debug"
    description = "Acesso de debug expira automaticamente"
    expression  = "request.time < timestamp(\"${var.debug_access_expiry}\")"
  }
}

##############################################
# 5. Organization Policy - desabilita criacao de
#    chaves de service account (previne vazamento
#    de credencial de longa duracao)
##############################################
resource "google_project_organization_policy" "disable_sa_key_creation" {
  project    = var.gcp_project_id
  constraint = "iam.disableServiceAccountKeyCreation"

  boolean_policy {
    enforced = true
  }
}
