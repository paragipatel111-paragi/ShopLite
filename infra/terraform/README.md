# ShopLite Task 2 – Terraform Infrastructure

This folder reconstructs Task 2 for the ShopLite Orders API assessment. It defines reusable modules for VPC networking, EKS, RDS PostgreSQL, ECR, and Secrets Manager/IRSA, with separate dev and prod environments.

## Important LocalStack limitation

LocalStack is useful for practicing the supported AWS APIs, but LocalStack Community does not provide a real EKS control plane or managed RDS PostgreSQL. A Terraform plan can still be generated without applying resources, but a successful plan is not proof that these resources were deployed. If the plan fails because LocalStack cannot answer an API/data-source request, use an AWS sandbox for the full plan or document the unsupported service. Do not run `terraform apply` against a paid account without approval.

## Prerequisites

- Terraform >= 1.5
- LocalStack running at http://localhost:4566 for local provider configuration
- For a real AWS plan, configure AWS credentials and set `localstack_enabled=false` in the environment tfvars (then use a sandbox account and review cost implications).

## Validate dev

```powershell
cd infra/terraform/environments/dev
terraform init -backend=false
terraform fmt -recursive
terraform validate
terraform plan
```

Repeat in `environments/prod`.

## Module design

- `networking`: VPC, two public and two private subnets, IGW, NAT gateways and routes. Dev uses one NAT to reduce cost; prod uses one NAT per AZ for availability.
- `eks`: EKS control plane, private managed node group, cluster and worker IAM roles/security group.
- `database`: private encrypted PostgreSQL RDS, 7-day backups, and security group ingress only from the worker-node security group.
- `ecr`: immutable image tags, scan-on-push, AES-256 encryption and lifecycle policy.
- `secrets`: random DB password is created in the environment root, stored in Secrets Manager, and exposed only through a narrowly scoped IRSA role for the `default/orders-api` service account.

## Security and state

- No password is declared in tfvars or exported as a Terraform output.
- Terraform state still contains sensitive resource attributes. Protect state with encryption and strict access controls; never commit state files.
- The optional S3 backend uses native S3 lockfiles (`use_lockfile=true`). Create the bucket and uncomment/configure the backend before using it.
- Replace the example `owner` tag and adjust account-specific naming before a real deployment.
- The sample EKS public endpoint is enabled for lab access; restrict `public_access_cidrs` before production use.

## Submission notes

This setup is infrastructure code, not a claim of successful AWS provisioning. Include the actual output of `terraform fmt -check`, `terraform validate`, `terraform plan`, TFLint and Checkov in your evidence. Review security findings and document any exceptions.
