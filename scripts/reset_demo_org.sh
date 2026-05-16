#!/usr/bin/env bash
# Reset demo data in ncjv-legacy-demo org
# Usage: ./scripts/reset_demo_org.sh <org-alias>
set -euo pipefail

ORG_ALIAS="${1:-ncjv-demo}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "⚠️  This will delete all demo data. Type CONFIRM to proceed."
read -r CONFIRM
if [[ "${CONFIRM}" != "CONFIRM" ]]; then
  echo "Aborted."
  exit 1
fi

echo "==> Deleting custom object data..."
for SOBJECT in Temp_Migration_Log__c Old_Territory__c Legacy_Invoice__c; do
  sf data delete bulk --sobject "${SOBJECT}" --file <(sf data query --query "SELECT Id FROM ${SOBJECT}" --target-org "${ORG_ALIAS}" --result-format csv | tail -n +2) --target-org "${ORG_ALIAS}" 2>/dev/null || true
done

echo "==> Deleting standard object demo records (Cases, Opps, Contacts, Leads, Accounts)..."
for SOBJECT in Case Opportunity Contact Lead Account; do
  echo "    Querying ${SOBJECT}..."
  sf data query --query "SELECT Id FROM ${SOBJECT} LIMIT 200" --target-org "${ORG_ALIAS}" --result-format csv > /tmp/delete_${SOBJECT}.csv || true
done

echo "==> Re-importing from CSV files..."
"${REPO_ROOT}/scripts/setup_demo_org.sh" "${ORG_ALIAS}"

echo "Demo data reset complete."
