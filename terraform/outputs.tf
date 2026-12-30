output "vpc_id" {
  description = "Wisecow VPC ID"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.this.name
}

output "eks_cluster_endpoint" {
  description = "EKS API endpoint"
  value       = aws_eks_cluster.this.endpoint
}

output "eks_cluster_version" {
  description = "EKS Kubernetes version"
  value       = aws_eks_cluster.this.version
}

output "eks_cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.this.arn
}

output "eks_node_role_arn" {
  description = "Worker-node IAM role ARN"
  value       = data.aws_iam_role.eks_node.arn
}

output "load_balancer_dns_name" {
  description = "Public DNS name of the Wisecow load balancer"
  value       = aws_lb.wisecow.dns_name
}
