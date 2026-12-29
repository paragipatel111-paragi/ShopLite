output "vpc_id" { value = module.networking.vpc_id }
output "private_subnet_ids" { value = module.networking.private_subnet_ids }
output "eks_cluster_name" { value = module.eks.cluster_name }
output "ecr_repository_url" { value = module.ecr.repository_url }
output "database_endpoint" { value = module.database.endpoint }
output "database_secret_arn" { value = module.secrets.secret_arn }
output "pod_iam_role_arn" { value = module.secrets.pod_iam_role_arn }
