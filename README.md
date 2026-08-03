# IAM Multi-Cloud com Terraform — AWS · GCP · Oracle Cloud

Provisionamento de IAM (Identity and Access Management) nas três clouds usando
Terraform, com foco em **least privilege** (menor privilégio) como princípio
central. Este projeto é um estudo/laboratório — projetado para ser aplicado
primeiro em conta/projeto de teste, nunca direto em produção.

## Por que "least privilege" é o fio condutor

Em qualquer cloud, o erro mais comum de IAM é dar acesso amplo demais "pra não
dar problema depois" (ex.: `AdministratorAccess`, papel `Owner`, ou política
`Owner:Manage all-resources`). Isso funciona até o dia em que uma credencial
vaza, um script tem bug, ou alguém erra o escopo de um comando — e o raio de
estrago é do tamanho do acesso concedido, não do que a tarefa realmente
precisava.

Este projeto aplica o oposto: cada identidade (usuário, service account, grupo
dinâmico) recebe **só as permissões que a função exige**, escopadas a
**recursos específicos** sempre que possível.

## Estrutura

```
terraform-multicloud-iam/
├── aws/          # IAM: grupos, políticas customizadas, MFA obrigatório
├── gcp/          # IAM: papéis customizados, service accounts, org policies
├── oracle/       # IAM: compartments, dynamic groups, políticas por verbo
├── SECURITY_PATTERNS.md   # comparativo dos 3 modelos de IAM lado a lado
└── README.md
```

Cada pasta de cloud é **independente** (providers e states separados) — dá pra
aplicar uma de cada vez, testando isoladamente.

## Como usar com segurança (leia antes de rodar)

1. **Nunca aplique direto numa conta com recursos reais em produção.**
   Crie uma conta/projeto/tenancy de teste (as três clouds têm free tier) e
   pratique lá primeiro.
2. **Sempre rode `terraform plan` antes de `apply`** e leia a saída inteira —
   IAM é a categoria de recurso onde um erro de escopo tem mais consequência.
3. **Nunca commite valores reais** (Account ID, Project ID, OCID, e-mails,
   ARNs) no Git. Use os arquivos `*.tfvars.example` como modelo e mantenha seu
   `terraform.tfvars` real fora do controle de versão (veja `.gitignore`).
4. **Estado do Terraform (`.tfstate`) contém dados sensíveis.** Para este
   laboratório, state local é aceitável; para uso real, migre para backend
   remoto com criptografia (S3+DynamoDB, GCS, ou Terraform Cloud).
5. Antes de aplicar em qualquer conta que sustente sistemas reais (mesmo que
   sua própria empresa), siga a mesma disciplina que você já aplica em
   produção: ambiente de teste primeiro, revisão do plano, e um caminho de
   rollback claro.

## O que cada cloud resolve de un jeito diferente

| Conceito | AWS | GCP | Oracle Cloud (OCI) |
|---|---|---|---|
| Unidade de permissão | IAM Policy (JSON) | IAM Role (bindings) | Policy (linguagem própria, por verbo) |
| Papel primitivo "perigoso" | `AdministratorAccess` | `Owner`/`Editor` | `Administer all-resources` |
| Identidade não-humana | IAM Role (assumida) | Service Account | Dynamic Group (baseado em atributos) |
| Escopo de isolamento | Conta / OU (Organizations) | Project / Folder | Compartment |
| MFA obrigatório | Password Policy + condição na policy | Org Policy constraint | Grupo com política de MFA |

Ver `SECURITY_PATTERNS.md` para o detalhe de cada um — esse comparativo é
ótimo material pro post futuro.
