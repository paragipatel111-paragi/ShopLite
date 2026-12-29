output "cluster_name" { value = aws_eks_cluster.this.name }
output "worker_security_group_id" { value = aws_security_group.nodes.id }
output "oidc_issuer_url" { value = aws_eks_cluster.this.identity[0].oidc[0].issuer }
