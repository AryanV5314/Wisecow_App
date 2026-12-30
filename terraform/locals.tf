locals {
  common_tags = {
    Project     = "Wisecow"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }

  public_subnets = [
    "10.0.101.0/24",
    "10.0.102.0/24"
  ]

  node_port = 30080
}
