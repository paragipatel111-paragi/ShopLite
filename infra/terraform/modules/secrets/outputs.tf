output "secret_arn" { value = aws_secretsmanager_secret.db.arn }
output "pod_iam_role_arn" { value = aws_iam_role.pod_secret_reader.arn }
