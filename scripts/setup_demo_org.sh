#!/usr/bin/env bash
# Setup script for ncjv-legacy-demo org
# Usage: ./scripts/setup_demo_org.sh <org-alias>
set -euo pipefail

ORG_ALIAS="${1:-ncjv-demo}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Authenticate if needed: sf org login web --alias ${ORG_ALIAS}"
echo "==> Deploying metadata to ${ORG_ALIAS}..."
sf project deploy start --source-dir "${REPO_ROOT}/force-app" --target-org "${ORG_ALIAS}" --wait 30

echo "==> Importing demo data (update AccountId placeholders first)..."
IMPORT_FILES=(
  "01_Account.csv"
  "02_Contact.csv"
  "03_Lead.csv"
  "04_Opportunity.csv"
  "05_Case.csv"
  "06_Legacy_Invoice__c.csv"
  "07_Old_Territory__c.csv"
  "08_Temp_Migration_Log__c.csv"
)

for f in "${IMPORT_FILES[@]}"; do
  SOBJECT=$(basename "$f" .csv | sed 's/^[0-9]*_//')
  echo "    Importing ${f} -> ${SOBJECT}"
  sf data import bulk --sobject "${SOBJECT}" --file "${REPO_ROOT}/data/${f}" --target-org "${ORG_ALIAS}" || true
done

echo "==> Running SFDX Scanner baseline..."
if command -v sf &>/dev/null; then
  sf scanner run --target "${REPO_ROOT}/force-app" \
    --format html \
    --outfile "${REPO_ROOT}/scanner-baseline.html" \
    --severity-threshold 3 || true
fi

echo ""
echo "=========================================="
echo "  NCJV Legacy Demo — Deploy Complete"
echo "=========================================="
echo ""
echo "Next steps:"
echo "  1. Install OrgCheck R2 from AppExchange"
echo "  2. Open scanner-baseline.html for violation baseline"
echo "  3. Review EPISODE_MAP.md for episode file mapping"
echo ""
echo "Bad patterns deployed (intentional curriculum):"
echo "  E1 Discovery    — Full org, 01_Account.csv, OrgCheck"
echo "  E2 Metadata     — BAD_*.cls, BAD_*Trigger, workflows"
echo "  E3 Data         — All CSV files"
echo "  E4 Automation   — Workflows, Legacy_* flows, triggers"
echo "  E5 Security     — Legacy_Full_Access, SOQL injection, FLS"
echo "  E6 DevOps       — salesforce_cicd_INCOMPLETE.yml"
echo "  E7 Integration  — BAD_IntegrationCallout, BAD_CaseEscalationService"
echo "  E8 Agentforce   — Modernized org (built live in session)"
echo ""
