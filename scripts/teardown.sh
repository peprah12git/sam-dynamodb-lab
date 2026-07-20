#!/usr/bin/env bash
# Teardown script for sam-dynamodb-lab
# Deletes both dev and prod stacks, empties and deletes artifact buckets,
# then deletes the bootstrap stack.
#
# Usage: ./scripts/teardown.sh
# Requires: AWS CLI with 'Peprah' profile configured

set -euo pipefail

REGION="eu-central-1"
PROFILE="Peprah"
ACCOUNT_ID="825765391206"

DEV_STACK="sam-dynamodb-lab-dev"
PROD_STACK="sam-dynamodb-lab-prod"
BOOTSTRAP_STACK="sam-dynamodb-lab-bootstrap"

DEV_BUCKET="sam-dynamodb-lab-artifacts-dev-${ACCOUNT_ID}"
PROD_BUCKET="sam-dynamodb-lab-artifacts-prod-${ACCOUNT_ID}"

echo ">>> Deleting dev stack: ${DEV_STACK}"
aws cloudformation delete-stack --stack-name "${DEV_STACK}" --region "${REGION}" --profile "${PROFILE}" || true
aws cloudformation wait stack-delete-complete --stack-name "${DEV_STACK}" --region "${REGION}" --profile "${PROFILE}" || true

echo ">>> Deleting prod stack: ${PROD_STACK}"
aws cloudformation delete-stack --stack-name "${PROD_STACK}" --region "${REGION}" --profile "${PROFILE}" || true
aws cloudformation wait stack-delete-complete --stack-name "${PROD_STACK}" --region "${REGION}" --profile "${PROFILE}" || true

echo ">>> Emptying dev artifact bucket: ${DEV_BUCKET}"
aws s3 rm "s3://${DEV_BUCKET}" --recursive --profile "${PROFILE}" || true

echo ">>> Emptying prod artifact bucket: ${PROD_BUCKET}"
aws s3 rm "s3://${PROD_BUCKET}" --recursive --profile "${PROFILE}" || true

echo ">>> Deleting bootstrap stack (removes both artifact buckets): ${BOOTSTRAP_STACK}"
aws cloudformation delete-stack --stack-name "${BOOTSTRAP_STACK}" --region "${REGION}" --profile "${PROFILE}" || true
aws cloudformation wait stack-delete-complete --stack-name "${BOOTSTRAP_STACK}" --region "${REGION}" --profile "${PROFILE}" || true

echo ">>> Teardown complete."
echo ">>> NOTE: The sam pipeline bootstrap resources (IAM roles + OIDC provider)"
echo ">>>       remain. Delete them manually via IAM console if needed:"
echo ">>>       - aws-sam-cli-managed-dev-pipel-*"
echo ">>>       - aws-sam-cli-managed-dev-p-CloudFormation*"
echo ">>>       - aws-sam-cli-managed-prod-pipe-*"
echo ">>>       - aws-sam-cli-managed-prod--CloudFormation*"
echo ">>>       - The OIDC provider is shared and can be reused; leave it."