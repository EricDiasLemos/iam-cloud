##############################################
# 1. Password Policy — exige senha forte + rotação
##############################################
resource "aws_iam_account_password_policy" "strict" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 5
}

##############################################
# 2. Política customizada de menor privilégio
#    Exemplo: acesso de LEITURA a um bucket S3 específico,
#    nunca "s3:*" em "Resource": "*"
##############################################
resource "aws_iam_policy" "s3_read_only_scoped" {
  name        = "s3-read-only-${var.project_name}"
  description = "Leitura apenas do bucket especifico do projeto - least privilege"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListBucketScoped"
        Effect = "Allow"
        Action = ["s3:ListBucket"]
        Resource = "arn:aws:s3:::${var.project_bucket_name}"
      },
      {
        Sid    = "ReadObjectsScoped"
        Effect = "Allow"
        Action = ["s3:GetObject"]
        Resource = "arn:aws:s3:::${var.project_bucket_name}/*"
      }
    ]
  })
}

##############################################
# 3. Politica que EXIGE MFA para qualquer acao sensivel
#    (deny se MFA nao estiver presente na sessao)
##############################################
resource "aws_iam_policy" "require_mfa" {
  name        = "require-mfa-${var.project_name}"
  description = "Nega qualquer chamada sem MFA ativo na sessao"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyAllExceptListedIfNoMFA"
        Effect    = "Deny"
        NotAction = [
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:ListMFADevices",
          "iam:ResyncMFADevice",
          "sts:GetSessionToken"
        ]
        Resource = "*"
        Condition = {
          BoolIfExists = {
            "aws:MultiFactorAuthPresent" = "false"
          }
        }
      }
    ]
  })
}

##############################################
# 4. Grupo, nao usuario individual, recebe as policies
#    (usuarios sao adicionados ao grupo - mais facil de auditar)
##############################################
resource "aws_iam_group" "project_readonly" {
  name = "${var.project_name}-readonly"
}

resource "aws_iam_group_policy_attachment" "attach_s3_readonly" {
  group      = aws_iam_group.project_readonly.name
  policy_arn = aws_iam_policy.s3_read_only_scoped.arn
}

resource "aws_iam_group_policy_attachment" "attach_require_mfa" {
  group      = aws_iam_group.project_readonly.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

##############################################
# 5. Role assumivel (para automacao/CI) em vez de
#    Access Key de longa duracao
##############################################
resource "aws_iam_role" "ci_deploy_role" {
  name = "${var.project_name}-ci-deploy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          # Restrinja a um provedor OIDC real (ex: GitHub Actions OIDC)
          # em vez de confiar em qualquer principal da conta.
          Federated = var.github_actions_oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:ref:refs/heads/main"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ci_deploy_scoped" {
  role       = aws_iam_role.ci_deploy_role.name
  policy_arn = aws_iam_policy.s3_read_only_scoped.arn
}
