aws_region         = "ap-south-1"
cluster_name       = "wisecow-eks-prod"
kubernetes_version = "1.35"

vpc_cidr = "10.0.0.0/16"

availability_zone_count = 2

eks_cluster_role_name = "Wisecow-EKS-Cluster-Role"
eks_node_role_name    = "Wisecow-EKS-Node-Role"

github_actions_role_name = "Wisecow-GitHubActions-Deploy"

node_instance_types = ["t3.medium"]

node_desired_size = 2
node_min_size     = 2
node_max_size     = 3
