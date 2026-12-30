data "aws_iam_role" "eks_cluster" {
  name = var.eks_cluster_role_name
}

data "aws_iam_role" "eks_node" {
  name = var.eks_node_role_name
}

data "aws_iam_role" "github_actions" {
  name = var.github_actions_role_name
}
