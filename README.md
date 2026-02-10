# demo-infra

Terraform infrastructure for 37 Azure subscriptions, bootstrapped from FinOps billing path analysis.

## Architecture

```
demo-infra/
├── modules/                    # Shared, reusable Terraform modules
│   ├── landing_zone/           # Resource groups (always created)
│   ├── log_analytics/          # Log Analytics Workspace
│   ├── sentinel/               # Microsoft Sentinel
│   ├── storage/                # Storage Account
│   ├── synapse/                # Synapse Workspace
│   ├── data_factory/           # Data Factory
│   ├── cognitive_services/     # Cognitive Services Account
│   ├── backup/                 # Recovery Services Vault
│   ├── azure_maps/             # Azure Maps Account
│   ├── sql_database/           # SQL Database + Server
│   ├── databricks/             # Databricks Workspace
│   └── functions/              # Function App (Premium)
├── subscriptions/              # One directory per Azure subscription
│   ├── tp-core-infra-prod-eu/
│   │   ├── main.tf             # Module composition
│   │   ├── variables.tf        # Input variables
│   │   ├── terraform.tfvars    # Feature flags + tags
│   │   └── backend.hcl         # Remote state config
│   ├── tp-finance-web-dev/
│   └── ... (37 total)
├── scripts/
│   ├── generate_subscriptions.py   # Generator script (idempotent)
│   └── bootstrap_commits.sh       # One-commit-per-subscription bootstrap
└── .github/workflows/
    ├── terraform-plan.yml          # PR: plan changed subscriptions
    ├── terraform-apply.yml         # Merge: apply changed subscriptions
    └── bootstrap-commit.yml        # One-time: commit each sub separately
```

## How it works

### Infra determination

Infrastructure modules are **not guessed** — they're derived from actual Azure billing meter categories observed in cost management data:

| Signal in billing data | Terraform module created |
|---|---|
| `log analytics` | Log Analytics Workspace |
| `sentinel` | Microsoft Sentinel (+ LAW) |
| `storage` | Storage Account |
| `azure synapse analytics` | Synapse Workspace |
| `azure data factory v2` | Data Factory |
| `cognitive services` | Cognitive Services Account |
| `backup` | Recovery Services Vault |
| `azure maps` | Azure Maps Account |
| `sql database` | SQL Database + Server |
| `azure databricks` | Databricks Workspace |
| `functions` | Function App (Premium) |

Services like Virtual Machines, Firewalls, and Dev Boxes are **intentionally excluded** — they're workload-level, not platform infra.

### Feature flags

Each subscription uses boolean flags (`enable_*`) in `terraform.tfvars` to toggle modules on/off. This makes it safe to add new modules later without affecting existing subscriptions.

### Per-subscription isolation

- Each subscription has its own Terraform state (`backend.hcl`)
- CI/CD runs plan/apply independently per subscription
- Changes to one subscription don't affect others

## Getting started

### Prerequisites

- Terraform >= 1.5
- Azure CLI (`az login`)
- GitHub CLI (`gh`) for PR workflows

### Local development

```bash
# Plan a single subscription
cd subscriptions/tp-finance-web-dev
terraform init -backend-config=backend.hcl
terraform plan

# Apply
terraform apply
```

### Bootstrap (one commit per subscription)

```bash
# Local
./scripts/bootstrap_commits.sh

# Or via GitHub Actions (workflow_dispatch)
gh workflow run bootstrap-commit.yml
```

### CI/CD

| Event | Workflow | Behavior |
|---|---|---|
| PR to `main` | `terraform-plan.yml` | Plans only changed subscriptions, comments on PR |
| Merge to `main` | `terraform-apply.yml` | Applies only changed subscriptions |
| Manual dispatch | `bootstrap-commit.yml` | Creates branch with per-subscription commits |

## Subscription inventory

| Domain | Subscription | Modules |
|---|---|---|
| core | tp-core-analytics-prod-us | storage |
| core | tp-core-bi-prod | databricks |
| core | tp-core-etl-prod-us | landing zone only |
| core | tp-core-infra-prod-eu | log_analytics, storage, cognitive_services |
| core | tp-core-streaming-test | storage |
| data | tp-data-integration-test | storage |
| data | tp-data-monitoring-test | storage |
| data | tp-data-streaming-prod | log_analytics, sentinel |
| data | tp-data-web-prod-eu | sql_database |
| finance | tp-finance-app-prod-us | azure_maps |
| finance | tp-finance-app-test | cognitive_services, functions |
| finance | tp-finance-etl-dev | log_analytics, sentinel |
| finance | tp-finance-web-dev | log_analytics, storage |
| hr | tp-hr-api-dev | backup |
| hr | tp-hr-bi-test | storage, backup |
| hr | tp-hr-integration-prod | cognitive_services |
| hr | tp-hr-ml-prod | storage |
| hr | tp-hr-web-dev | data_factory |
| marketing | tp-marketing-analytics-prod-eu | landing zone only |
| marketing | tp-marketing-app-prod-eu | landing zone only |
| marketing | tp-marketing-billing-prod | landing zone only |
| marketing | tp-marketing-identity-dev | synapse |
| marketing | tp-marketing-infra-prod-apac | landing zone only |
| marketing | tp-marketing-monitoring-test | synapse |
| ops | tp-ops-analytics-prod | synapse |
| ops | tp-ops-etl-test | landing zone only |
| platform | tp-platform-monitoring-test | landing zone only |
| platform | tp-platform-streaming-dev | landing zone only |
| research | tp-research-api-prod | storage |
| research | tp-research-etl-dev | landing zone only |
| research | tp-research-identity-prod | log_analytics, synapse |
| research | tp-research-ml-dev | landing zone only |
| sales | tp-sales-etl-prod-us | sql_database |
| sales | tp-sales-web-prod-apac | backup |
| security | tp-security-analytics-prod | storage |
| security | tp-security-bi-prod | backup |
| security | tp-security-infra-prod | log_analytics, cognitive_services |
