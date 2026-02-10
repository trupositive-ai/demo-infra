#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────────
# Bootstrap script: commits each subscription's infra separately
#
# Usage:
#   ./scripts/bootstrap_commits.sh
#
# This creates a dedicated branch with:
#   1. One commit for shared modules
#   2. One commit PER subscription (37 commits)
#   3. One commit for CI/CD and supporting files
# ──────────────────────────────────────────────────────────────────────────────

BRANCH="bootstrap/subscription-infra-$(date +%Y%m%d%H%M%S)"

echo "Creating bootstrap branch: $BRANCH"
git checkout -b "$BRANCH"

# ── Step 1: Commit shared modules ────────────────────────────────────────────
echo ""
echo "=== Committing shared modules ==="
git add modules/
git commit -m "infra(modules): add shared Terraform modules

Add reusable modules for:
- landing_zone: resource groups per subscription
- log_analytics: Log Analytics Workspace
- sentinel: Microsoft Sentinel
- storage: Storage Account
- synapse: Synapse Workspace
- data_factory: Data Factory
- cognitive_services: Cognitive Services
- backup: Recovery Services Vault
- azure_maps: Azure Maps
- sql_database: SQL Database
- databricks: Databricks Workspace
- functions: Function App (Premium)"

# ── Step 2: Commit each subscription separately ─────────────────────────────
echo ""
echo "=== Committing subscriptions (one per commit) ==="
for sub_dir in subscriptions/*/; do
  sub_name=$(basename "$sub_dir")
  echo "  Committing: $sub_name"
  git add "$sub_dir"
  git commit -m "infra($sub_name): bootstrap subscription infrastructure

Subscription: $sub_name
Generated from FinOps billing path analysis.
Includes landing zone and detected platform resources."
done

# ── Step 3: Commit CI/CD and supporting files ────────────────────────────────
echo ""
echo "=== Committing CI/CD and supporting files ==="
git add .github/ scripts/ .gitignore README.md 2>/dev/null || true
git commit -m "ci: add GitHub Actions workflows for per-subscription Terraform

- terraform-plan.yml: runs plan on PR for changed subscriptions
- terraform-apply.yml: runs apply on merge to main
- bootstrap-commit.yml: one-time bootstrap workflow
- bootstrap_commits.sh: local bootstrap script" 2>/dev/null || true

# ── Summary ──────────────────────────────────────────────────────────────────
echo ""
echo "=== Bootstrap complete ==="
echo "Branch: $BRANCH"
echo "Total commits: $(git rev-list --count HEAD)"
echo ""
echo "To push:  git push -u origin $BRANCH"
echo "To PR:    gh pr create --title 'Bootstrap subscription infra' --base main"
