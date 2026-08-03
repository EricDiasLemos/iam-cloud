##############################################
# 1. Compartment dedicado - isola os recursos deste
#    projeto do resto da tenancy (equivalente a
#    "project" no GCP ou "conta/OU" na AWS)
##############################################
resource "oci_identity_compartment" "project_compartment" {
  compartment_id = var.tenancy_ocid
  name           = var.project_name
  description    = "Compartment isolado para o projeto ${var.project_name}"
  enable_delete  = false
}

##############################################
# 2. Dynamic Group - agrupa instancias/recursos por
#    ATRIBUTO (ex: estar num compartment especifico),
#    nao por usuario individual. Equivalente conceitual
#    a uma IAM Role da AWS assumida por um servico.
##############################################
resource "oci_identity_dynamic_group" "app_instances" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-app-instances"
  description    = "Instancias de aplicacao deste projeto"

  matching_rule = "ALL {instance.compartment.id = '${oci_identity_compartment.project_compartment.id}'}"
}

##############################################
# 3. Policy de MENOR PRIVILEGIO, escrita por VERBO.
#    OCI usa verbos com escopo crescente:
#      inspect < read < use < manage
#    Nunca use "manage all-resources" quando um verbo
#    mais restrito resolve.
##############################################
resource "oci_identity_policy" "app_instances_least_privilege" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-least-privilege-policy"
  description    = "Acesso minimo necessario para as instancias da aplicacao"

  statements = [
    # Le objetos do Object Storage do compartment do projeto - sem escrever
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to read objects in compartment ${oci_identity_compartment.project_compartment.name}",

    # Usa (nao gerencia) segredos do Vault - o suficiente pra ler credenciais
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to use secret-family in compartment ${oci_identity_compartment.project_compartment.name}",

    # Inspeciona metricas - so visualizacao, sem alterar configuracao
    "Allow dynamic-group ${oci_identity_dynamic_group.app_instances.name} to inspect metrics in compartment ${oci_identity_compartment.project_compartment.name}",
  ]
}

##############################################
# 4. Grupo de administradores do projeto (usuarios
#    humanos) - "manage" mas escopado ao compartment,
#    nunca a tenancy inteira
##############################################
resource "oci_identity_group" "project_admins" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-admins"
  description    = "Administradores do compartment do projeto (nao da tenancy)"
}

resource "oci_identity_policy" "project_admins_scoped" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-admins-scoped-policy"
  description    = "Admins gerenciam SOMENTE o compartment do projeto"

  statements = [
    "Allow group ${oci_identity_group.project_admins.name} to manage all-resources in compartment ${oci_identity_compartment.project_compartment.name}",
  ]
}

##############################################
# 5. Requer MFA para o grupo de administradores
##############################################
resource "oci_identity_policy" "require_mfa_for_admins" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-require-mfa-policy"
  description    = "Nega acoes de gerenciamento sem MFA ativo"

  statements = [
    "Allow group ${oci_identity_group.project_admins.name} to manage all-resources in compartment ${oci_identity_compartment.project_compartment.name} where request.user.mfaTotpVerified='true'",
  ]
}
