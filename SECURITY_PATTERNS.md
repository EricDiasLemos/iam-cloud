# Padrões de Segurança de IAM — AWS vs GCP vs Oracle Cloud

Comparativo dos padrões de menor privilégio aplicados neste projeto,
lado a lado. Útil como referência de estudo e como base para conteúdo
técnico (post, documentação interna).

## 1. Unidade de permissão

| Cloud | Como funciona |
|---|---|
| **AWS** | Políticas JSON (`Statement`) anexadas a usuários, grupos ou roles. Cada statement define `Effect`, `Action`, `Resource` e opcionalmente `Condition`. |
| **GCP** | "Bindings" — associam um **papel** (conjunto de permissões) a um **member** (usuário, service account, grupo) num **recurso** (projeto, pasta, org). Papéis podem ser primitivos, predefinidos ou customizados. |
| **OCI** | Policies escritas em linguagem quase natural: `Allow <grupo> to <verbo> <recurso> in compartment <nome>`. Os verbos (`inspect`, `read`, `use`, `manage`) já definem o grau de acesso — não é preciso listar ações uma a uma como na AWS. |

## 2. O papel "perigoso" que cada cloud tenta te afastar

- **AWS:** `AdministratorAccess` — acesso total à conta. Evite anexar a
  usuário/grupo; se necessário, prefira uma role assumida com `Condition`
  de MFA e tempo limitado.
- **GCP:** papéis primitivos `Owner` e `Editor` — concedem permissão em
  **todos** os serviços do projeto, inclusive os que a identidade nunca vai
  usar. Prefira sempre papéis predefinidos granulares ou customizados.
- **OCI:** `manage all-resources` na tenancy inteira (sem restringir a um
  compartment) — equivalente ao Owner do GCP. Sempre escope a um
  compartment específico.

## 3. Identidade não-humana (a que mais vaza em incidentes reais)

| Cloud | Padrão seguro | Antipadrão comum |
|---|---|---|
| AWS | IAM Role assumida via STS (OIDC do CI, ou EC2 Instance Profile) — credenciais temporárias | Access Key de longa duração salva em variável de ambiente ou, pior, no código |
| GCP | Service Account dedicada por função, sem chave JSON baixada (usa Workload Identity) | Usar a *default compute service account* (que ganha `Editor` por padrão) com chave JSON exportada |
| OCI | Dynamic Group — identifica instâncias/recursos por atributo, sem credencial fixa | Usuário "de serviço" com senha e API key compartilhada entre aplicações |

## 4. Escopo de isolamento (hierarquia)

- **AWS:** Conta → (opcionalmente) Organizational Unit via AWS Organizations.
- **GCP:** Organização → Pasta → **Projeto** (a unidade prática do dia a dia).
- **OCI:** Tenancy → **Compartment** (pode ser aninhado; é o equivalente mais
  próximo do "Project" do GCP, mas dentro de uma única tenancy).

## 5. MFA obrigatório — como cada cloud aplica

- **AWS:** `aws_iam_account_password_policy` (regras de senha) +
  `Condition: aws:MultiFactorAuthPresent` numa policy que nega ação sem MFA
  ativo na sessão.
- **GCP:** aplicado via **Org Policy** / Context-Aware Access (Google
  Workspace), não diretamente numa IAM policy do projeto.
- **OCI:** condição `request.user.mfaTotpVerified='true'` diretamente no
  statement da policy.

## 6. Acesso temporário / condicional

- **AWS:** `Condition` com `aws:CurrentTime` ou tags de sessão.
- **GCP:** **IAM Conditions** — expressão CEL avaliada em tempo de
  requisição (ex.: `request.time < timestamp("...")`), como usado neste
  projeto para o acesso de debug.
- **OCI:** condições dentro do próprio statement da policy (ex.: baseado em
  tag do recurso, ou verificação de MFA).

## 7. Lição central (para o post)

Nas três clouds, o padrão de menor privilégio segue a mesma lógica, só muda
a sintaxe:

1. **Nunca conceda o papel/policy "tudo pode" por conveniência.**
2. **Isole por compartment/projeto/OU**, não misture recursos de
   propósitos diferentes no mesmo escopo.
3. **Prefira identidade não-humana com credencial temporária** a
   usuário/chave fixa compartilhada.
4. **Exija MFA para qualquer ação de gerenciamento.**
5. **Termine com `terraform plan` revisado** — em IAM, revisar o *diff*
   antes de aplicar é o que evita o erro de escopo mais caro de corrigir
   depois.
