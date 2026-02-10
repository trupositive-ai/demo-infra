#!/usr/bin/env python3
"""
Generate Terraform subscription directories from FinOps path data.

Subscription → infra mapping derived deterministically from Azure cost management
meter categories observed in the billing paths. Only "platform infra" is created
(workspaces, accounts, vaults), never workloads (VMs, disks, SKUs, pipelines).

Rule engine:
  - log analytics       → Log Analytics Workspace
  - sentinel            → Sentinel + Log Analytics (sentinel requires LAW)
  - azure synapse       → Synapse Workspace
  - azure data factory   → Data Factory
  - storage             → Storage Account
  - backup              → Recovery Services Vault
  - cognitive services  → Cognitive Services Account
  - azure maps          → Azure Maps Account
  - sql database        → SQL Database + Server
  - azure databricks    → Databricks Workspace
  - functions           → Function App (Premium plan)
"""

import os
import re
import textwrap

# ──────────────────────────────────────────────────────────────────────────────
# Ground truth: subscription → infra flags (extracted from billing paths)
# ──────────────────────────────────────────────────────────────────────────────
SUBSCRIPTIONS = {
    "tp-core-analytics-prod-us": {
        "storage": True,
    },
    "tp-core-bi-prod": {
        "databricks": True,
    },
    "tp-core-etl-prod-us": {
        # Only unassigned meters — landing zone only
    },
    "tp-core-infra-prod-eu": {
        "log_analytics": True,
        "storage": True,
        "cognitive_services": True,
    },
    "tp-core-streaming-test": {
        "storage": True,
    },
    "tp-data-integration-test": {
        "storage": True,
    },
    "tp-data-monitoring-test": {
        "storage": True,
    },
    "tp-data-streaming-prod": {
        "log_analytics": True,  # sentinel requires LAW
        "sentinel": True,
    },
    "tp-data-web-prod-eu": {
        "sql_database": True,
    },
    "tp-finance-app-prod-us": {
        "azure_maps": True,
    },
    "tp-finance-app-test": {
        "cognitive_services": True,
        "functions": True,
    },
    "tp-finance-etl-dev": {
        "log_analytics": True,  # sentinel requires LAW
        "sentinel": True,
    },
    "tp-finance-web-dev": {
        "log_analytics": True,
        "storage": True,
    },
    "tp-hr-api-dev": {
        "backup": True,
    },
    "tp-hr-bi-test": {
        "storage": True,
        "backup": True,
    },
    "tp-hr-integration-prod": {
        "cognitive_services": True,
    },
    "tp-hr-ml-prod": {
        "storage": True,
    },
    "tp-hr-web-dev": {
        "data_factory": True,
    },
    "tp-marketing-analytics-prod-eu": {
        # Only VMs in paths — landing zone only
    },
    "tp-marketing-app-prod-eu": {
        # Firewall/VirtualWAN/DNS — network-level, not auto-created
    },
    "tp-marketing-billing-prod": {
        # App Service / VMs only — landing zone only
    },
    "tp-marketing-identity-dev": {
        "synapse": True,
    },
    "tp-marketing-infra-prod-apac": {
        # Only unassigned meters — landing zone only
    },
    "tp-marketing-monitoring-test": {
        "synapse": True,
    },
    "tp-ops-analytics-prod": {
        "synapse": True,
    },
    "tp-ops-etl-test": {
        # Only VMs in paths — landing zone only
    },
    "tp-platform-monitoring-test": {
        # Only VMs in paths — landing zone only
    },
    "tp-platform-streaming-dev": {
        # Dev Box only — not auto-created
    },
    "tp-research-api-prod": {
        "storage": True,
    },
    "tp-research-etl-dev": {
        # Firewall only — not auto-created
    },
    "tp-research-identity-prod": {
        "log_analytics": True,
        "synapse": True,
    },
    "tp-research-ml-dev": {
        # Firewall only — not auto-created
    },
    "tp-sales-etl-prod-us": {
        "sql_database": True,
    },
    "tp-sales-web-prod-apac": {
        "backup": True,
    },
    "tp-security-analytics-prod": {
        "storage": True,
    },
    "tp-security-bi-prod": {
        "backup": True,
    },
    "tp-security-infra-prod": {
        "log_analytics": True,
        "cognitive_services": True,
    },
}

ALL_FLAGS = [
    "log_analytics",
    "sentinel",
    "storage",
    "synapse",
    "data_factory",
    "cognitive_services",
    "backup",
    "azure_maps",
    "sql_database",
    "databricks",
    "functions",
]


def parse_subscription(name):
    """Extract domain, env, and location from subscription name."""
    # Pattern: tp-{domain}-{service}-{env}[-{region}]
    parts = name.replace("tp-", "", 1).split("-")

    # Domain is always first
    domain = parts[0]

    # Env detection
    env = "prod"
    for p in parts:
        if p in ("dev", "test", "prod"):
            env = p
            break

    # Region detection from suffix
    location = "westeurope"  # default
    if name.endswith("-eu"):
        location = "westeurope"
    elif name.endswith("-us"):
        location = "eastus"
    elif name.endswith("-apac"):
        location = "australiaeast"

    return domain, env, location


def sanitize_storage_name(sub_name):
    """Create a valid storage account name (3-24 chars, lowercase alphanumeric)."""
    clean = re.sub(r"[^a-z0-9]", "", sub_name.replace("tp-", "st"))
    return clean[:24]


def sanitize_synapse_storage(sub_name):
    """Create a valid storage account name for synapse data lake."""
    clean = re.sub(r"[^a-z0-9]", "", sub_name.replace("tp-", "dl"))
    return clean[:24]


def sanitize_func_storage(sub_name):
    """Create a valid storage account name for function app."""
    clean = re.sub(r"[^a-z0-9]", "", sub_name.replace("tp-", "fn"))
    return clean[:24]


def generate_main_tf(sub_name, flags):
    """Generate main.tf for a subscription."""
    domain, env, location = parse_subscription(sub_name)

    lines = []
    lines.append(textwrap.dedent("""\
        terraform {
          required_version = ">= 1.5"

          required_providers {
            azurerm = {
              source  = "hashicorp/azurerm"
              version = "~> 3.0"
            }
          }

          backend "azurerm" {}
        }

        provider "azurerm" {
          features {}
        }

        # ──────────────────────────────────────────────────────────────────────
        # Landing Zone (always created)
        # ──────────────────────────────────────────────────────────────────────
        module "lz" {
          source            = "../../modules/landing_zone"
          subscription_name = var.subscription_name
          location          = var.location
          tags              = var.tags
        }
    """))

    if flags.get("log_analytics"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Log Analytics Workspace
            # ──────────────────────────────────────────────────────────────────────
            module "log_analytics" {
              source   = "../../modules/log_analytics"
              count    = var.enable_log_analytics ? 1 : 0
              name     = "law-${var.subscription_name}"
              location = var.location
              rg_name  = module.lz.rg_monitoring
              tags     = var.tags
            }
        """))

    if flags.get("sentinel"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Microsoft Sentinel (on top of Log Analytics)
            # ──────────────────────────────────────────────────────────────────────
            module "sentinel" {
              source = "../../modules/sentinel"
              count  = var.enable_sentinel ? 1 : 0
              law_id = module.log_analytics[0].id
            }
        """))

    if flags.get("storage"):
        storage_name = sanitize_storage_name(sub_name)
        lines.append(textwrap.dedent(f"""\
            # ──────────────────────────────────────────────────────────────────────
            # Storage Account
            # ──────────────────────────────────────────────────────────────────────
            module "storage" {{
              source   = "../../modules/storage"
              count    = var.enable_storage ? 1 : 0
              name     = "{storage_name}"
              location = var.location
              rg_name  = module.lz.rg_data
              tags     = var.tags
            }}
        """))

    if flags.get("synapse"):
        syn_storage = sanitize_synapse_storage(sub_name)
        lines.append(textwrap.dedent(f"""\
            # ──────────────────────────────────────────────────────────────────────
            # Synapse Workspace
            # ──────────────────────────────────────────────────────────────────────
            module "synapse" {{
              source               = "../../modules/synapse"
              count                = var.enable_synapse ? 1 : 0
              name                 = "syn-${{var.subscription_name}}"
              storage_account_name = "{syn_storage}"
              location             = var.location
              rg_name              = module.lz.rg_data
              tags                 = var.tags
            }}
        """))

    if flags.get("data_factory"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Data Factory
            # ──────────────────────────────────────────────────────────────────────
            module "data_factory" {
              source   = "../../modules/data_factory"
              count    = var.enable_data_factory ? 1 : 0
              name     = "adf-${var.subscription_name}"
              location = var.location
              rg_name  = module.lz.rg_data
              tags     = var.tags
            }
        """))

    if flags.get("cognitive_services"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Cognitive Services
            # ──────────────────────────────────────────────────────────────────────
            module "cognitive_services" {
              source   = "../../modules/cognitive_services"
              count    = var.enable_cognitive_services ? 1 : 0
              name     = "cog-${var.subscription_name}"
              location = var.location
              rg_name  = module.lz.rg_ai
              tags     = var.tags
            }
        """))

    if flags.get("backup"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Recovery Services Vault (Backup)
            # ──────────────────────────────────────────────────────────────────────
            module "backup" {
              source   = "../../modules/backup"
              count    = var.enable_backup ? 1 : 0
              name     = "rsv-${var.subscription_name}"
              location = var.location
              rg_name  = module.lz.rg_backup
              tags     = var.tags
            }
        """))

    if flags.get("azure_maps"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Azure Maps
            # ──────────────────────────────────────────────────────────────────────
            module "azure_maps" {
              source  = "../../modules/azure_maps"
              count   = var.enable_azure_maps ? 1 : 0
              name    = "maps-${var.subscription_name}"
              rg_name = module.lz.rg_app
              tags    = var.tags
            }
        """))

    if flags.get("sql_database"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # SQL Database
            # ──────────────────────────────────────────────────────────────────────
            module "sql_database" {
              source        = "../../modules/sql_database"
              count         = var.enable_sql_database ? 1 : 0
              server_name   = "sql-${var.subscription_name}"
              database_name = "sqldb-${var.subscription_name}"
              location      = var.location
              rg_name       = module.lz.rg_data
              tags          = var.tags
            }
        """))

    if flags.get("databricks"):
        lines.append(textwrap.dedent("""\
            # ──────────────────────────────────────────────────────────────────────
            # Databricks Workspace
            # ──────────────────────────────────────────────────────────────────────
            module "databricks" {
              source   = "../../modules/databricks"
              count    = var.enable_databricks ? 1 : 0
              name     = "dbw-${var.subscription_name}"
              location = var.location
              rg_name  = module.lz.rg_data
              tags     = var.tags
            }
        """))

    if flags.get("functions"):
        func_storage = sanitize_func_storage(sub_name)
        lines.append(textwrap.dedent(f"""\
            # ──────────────────────────────────────────────────────────────────────
            # Function App (Premium)
            # ──────────────────────────────────────────────────────────────────────
            module "functions" {{
              source               = "../../modules/functions"
              count                = var.enable_functions ? 1 : 0
              name                 = "func-${{var.subscription_name}}"
              plan_name            = "asp-${{var.subscription_name}}"
              storage_account_name = "{func_storage}"
              location             = var.location
              rg_name              = module.lz.rg_app
              tags                 = var.tags
            }}
        """))

    return "\n".join(lines)


def generate_variables_tf(flags):
    """Generate variables.tf for a subscription."""
    lines = []
    lines.append(textwrap.dedent("""\
        variable "subscription_name" {
          description = "Name of the Azure subscription"
          type        = string
        }

        variable "location" {
          description = "Primary Azure region"
          type        = string
        }

        variable "tags" {
          description = "Tags to apply to all resources"
          type        = map(string)
          default     = {}
        }
    """))

    flag_vars = {
        "log_analytics":      "Enable Log Analytics Workspace",
        "sentinel":           "Enable Microsoft Sentinel",
        "storage":            "Enable Storage Account",
        "synapse":            "Enable Synapse Workspace",
        "data_factory":       "Enable Data Factory",
        "cognitive_services": "Enable Cognitive Services",
        "backup":             "Enable Recovery Services Vault",
        "azure_maps":         "Enable Azure Maps",
        "sql_database":       "Enable SQL Database",
        "databricks":         "Enable Databricks Workspace",
        "functions":          "Enable Function App",
    }

    for flag in ALL_FLAGS:
        if flags.get(flag):
            lines.append(textwrap.dedent(f"""\
                variable "enable_{flag}" {{
                  description = "{flag_vars[flag]}"
                  type        = bool
                  default     = false
                }}
            """))

    return "\n".join(lines)


def generate_tfvars(sub_name, flags):
    """Generate terraform.tfvars for a subscription."""
    domain, env, location = parse_subscription(sub_name)

    lines = []
    lines.append(f'subscription_name = "{sub_name}"')
    lines.append(f'location          = "{location}"')
    lines.append("")
    lines.append("tags = {")
    lines.append(f'  domain      = "{domain}"')
    lines.append(f'  environment = "{env}"')
    lines.append(f'  managed_by  = "terraform"')
    lines.append("}")
    lines.append("")

    # Set all flags
    for flag in ALL_FLAGS:
        if flags.get(flag):
            padded = f"enable_{flag}".ljust(30)
            lines.append(f"{padded} = true")

    return "\n".join(lines) + "\n"


def generate_backend_conf(sub_name):
    """Generate backend.hcl for remote state config."""
    domain, env, location = parse_subscription(sub_name)
    return textwrap.dedent(f"""\
        resource_group_name  = "rg-terraform-state"
        storage_account_name = "stterraformstate"
        container_name       = "tfstate"
        key                  = "{sub_name}/terraform.tfstate"
    """)


def main():
    base = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "subscriptions")
    os.makedirs(base, exist_ok=True)

    for sub_name in sorted(SUBSCRIPTIONS.keys()):
        flags = SUBSCRIPTIONS[sub_name]
        sub_dir = os.path.join(base, sub_name)
        os.makedirs(sub_dir, exist_ok=True)

        # main.tf
        with open(os.path.join(sub_dir, "main.tf"), "w") as f:
            f.write(generate_main_tf(sub_name, flags))

        # variables.tf
        with open(os.path.join(sub_dir, "variables.tf"), "w") as f:
            f.write(generate_variables_tf(flags))

        # terraform.tfvars
        with open(os.path.join(sub_dir, "terraform.tfvars"), "w") as f:
            f.write(generate_tfvars(sub_name, flags))

        # backend.hcl
        with open(os.path.join(sub_dir, "backend.hcl"), "w") as f:
            f.write(generate_backend_conf(sub_name))

        enabled = [k for k in ALL_FLAGS if flags.get(k)]
        if enabled:
            print(f"  {sub_name}: landing_zone + {', '.join(enabled)}")
        else:
            print(f"  {sub_name}: landing_zone only")

    print(f"\nGenerated {len(SUBSCRIPTIONS)} subscription directories in {base}")


if __name__ == "__main__":
    main()
