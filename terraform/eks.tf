module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.31.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  create_iam_role = false
  iam_role_arn    = data.aws_iam_role.eks_cluster.arn

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  endpoint_private_access = true
  endpoint_public_access  = true

  endpoint_public_access_cidrs = ["0.0.0.0/0"]

  authentication_mode                      = "API_AND_CONFIG_MAP"
  enable_cluster_creator_admin_permissions = true
  enable_irsa                              = true
  enabled_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  addons = {
    coredns = {
      most_recent = true
    }

    eks-pod-identity-agent = {
      most_recent    = true
      before_compute = true
    }

    kube-proxy = {
      most_recent = true
    }

    vpc-cni = {
      most_recent    = true
      before_compute = true
    }
  }

  access_entries = {
    github_actions = {
      principal_arn = data.aws_iam_role.github_actions.arn

      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  eks_managed_node_groups = {
    wisecow = {
      name            = "wisecow-eks-prod-ng"
      use_name_prefix = false

      create_iam_role = false
      iam_role_arn    = data.aws_iam_role.eks_node.arn

      subnet_ids = module.vpc.private_subnets

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"

      ami_type  = "AL2023_x86_64_STANDARD"
      disk_size = 30

      labels = {
        workload = "wisecow"
      }

      update_config = {
        max_unavailable = 1
      }

      tags = local.common_tags
    }
  }

  tags = local.common_tags
}
