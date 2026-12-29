data "tls_certificate" "eks" { url = var.oidc_issuer_url }
locals { oidc_hostpath = replace(var.oidc_issuer_url, "https://", "") }
resource "aws_iam_openid_connect_provider" "eks" {
  url             = var.oidc_issuer_url
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  tags            = var.tags
}
resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.name}/database"
  description             = "ShopLite orders API database credentials"
  recovery_window_in_days = 7
  tags                    = var.tags
}
resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    host     = var.db_endpoint
    port     = var.db_port
    database = var.db_name
    username = var.db_username
    password = var.db_password
  })
}
data "aws_iam_policy_document" "pod_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.eks.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_hostpath}:sub"
      values   = ["system:serviceaccount:${var.namespace}:${var.service_account_name}"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_hostpath}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}
resource "aws_iam_role" "pod_secret_reader" {
  name               = "${var.name}-pod-secret-reader"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
  tags               = var.tags
}
resource "aws_iam_policy" "read_own_secret" {
  name = "${var.name}-read-own-db-secret"
  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [{ Effect = "Allow", Action = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"], Resource = aws_secretsmanager_secret.db.arn }]
  })
  tags = var.tags
}
resource "aws_iam_role_policy_attachment" "pod_secret_reader" {
  role       = aws_iam_role.pod_secret_reader.name
  policy_arn = aws_iam_policy.read_own_secret.arn
}
