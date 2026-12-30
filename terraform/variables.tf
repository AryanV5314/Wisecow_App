variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "wisecow-eks-prod"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version supported in the selected region"
  type        = string
  default     = "1.35"
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone_count" {
  description = "Number of Availability Zones"
  type        = number
  default     = 2
}

variable "eks_cluster_role_name" {
  description = "Existing EKS cluster IAM role"
  type        = string
  default     = "Wisecow-EKS-Cluster-Role"
}

variable "eks_node_role_name" {
  description = "Existing EKS worker-node IAM role"
  type        = string
  default     = "Wisecow-EKS-Node-Role"
}

variable "github_actions_role_name" {
  description = "Existing GitHub Actions OIDC IAM role"
  type        = string
  default     = "Wisecow-GitHubActions-Deploy"
}

variable "node_instance_types" {
  description = "EC2 instance types for EKS worker nodes"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  description = "Desired worker-node count"
  type        = number
  default     = 1
}

variable "node_min_size" {
  description = "Minimum worker-node count"
  type        = number
  default     = 1
}

variable "node_max_size" {
  description = "Maximum worker-node count"
  type        = number
  default     = 2
}
