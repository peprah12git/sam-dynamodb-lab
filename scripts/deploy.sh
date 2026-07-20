#!/usr/bin/env bash
# Local manual deploy helper. Usage:
#   ./scripts/deploy.sh dev
#   ./scripts/deploy.sh prod

set -euo pipefail
ENV=${1:-dev}
sam validate --lint
sam build
sam deploy --config-env "${ENV}" --profile Peprah