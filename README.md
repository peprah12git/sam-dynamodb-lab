# Deploy DynamoDB Table with AWS SAM

A DynamoDB table (`students-table`) provisioned via AWS SAM, deployed to separate `dev` and `prod` environments through GitHub Actions using OIDC — no long-lived AWS credentials stored in GitHub.

## Architecture

- **Table:** `students-table-<env>`, On-Demand billing, `STANDARD_INFREQUENT_ACCESS` table class
- **Schema:** partition key `studentId`, non-key attributes `programId` and `status`
- **GSIs:** `programId-index` and `status-index`, both `ProjectionType: ALL`
- **Two CloudFormation stacks:** `sam-dynamodb-lab-dev` and `sam-dynamodb-lab-prod`
- **Two dedicated S3 artifact buckets:** one per environment (provisioned by `bootstrap.yaml`)
- **Two independent GitHub Actions workflows:** `deploy-dev.yaml` and `deploy-prod.yaml`

## Repository layout

```
.
├── template.yaml                      # DynamoDB table (SAM template)
├── bootstrap.yaml                     # S3 artifact buckets (CloudFormation)
├── samconfig.toml                     # dev/prod deploy profiles
├── .github/workflows/
│   ├── deploy-dev.yaml                # auto-deploy on push to main
│   └── deploy-prod.yaml               # manual deploy via workflow_dispatch
└── scripts/
    ├── deploy.sh                      # local manual deploy helper
    └── teardown.sh                    # deletes all lab resources
```

## Deployment pipelines

**Dev** — triggers on push to `main`, deploys to `sam-dynamodb-lab-dev`, uploads artifacts to `sam-dynamodb-lab-artifacts-dev-<account-id>`.

**Prod** — manually triggered via `workflow_dispatch` from the GitHub Actions UI, gated by the `production` GitHub environment, deploys to `sam-dynamodb-lab-prod`, uploads artifacts to `sam-dynamodb-lab-artifacts-prod-<account-id>`.

Both workflows use short-lived credentials via AWS OIDC — no `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` stored anywhere.

## Local deploy

Requires the `Peprah` AWS profile configured locally.

```bash
./scripts/deploy.sh dev    # or prod
```

## Verification

Both tables were verified via the AWS Console:
- Item inserts on the primary key
- Table scan returns items
- GSI queries on both `programId-index` and `status-index` return matching items

## Teardown

```bash
./scripts/teardown.sh
```

Deletes both env stacks, empties and deletes both artifact buckets, and deletes the bootstrap stack. SAM-managed IAM roles and the shared OIDC provider must be deleted manually via the IAM console if desired (the script prints their names on exit).