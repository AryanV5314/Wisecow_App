# Wisecow App – AWS EKS DevOps Project

## 1. Project Overview

Wisecow App is a containerized application deployed to Amazon Elastic Kubernetes Service (Amazon EKS). This project demonstrates containerization, infrastructure provisioning, continuous integration, continuous deployment, Kubernetes workload management, and AWS identity-based deployment automation.

- **GitHub repository:** [AryanV5314/Wisecow_App](https://github.com/AryanV5314/Wisecow_App)
- **Deployment branch:** `main`
- **AWS Region:** `ap-south-1`
- **EKS cluster:** `wisecow-eks-prod`
- **Kubernetes namespace:** `wisecow`
- **Docker Hub image:** `aryanvaishnani5341/wisecow`

This README documents the project setup, AWS resources, GitHub settings, IAM roles and policies, and the names of repository files. It does not reproduce Dockerfiles, YAML files, or Terraform source code.

## 2. Technology Stack

| Area | Technology |
|---|---|
| Application | Bash-based Wisecow application |
| Containerization | Docker |
| Container registry | Docker Hub |
| Container orchestration | Kubernetes |
| Managed Kubernetes | Amazon EKS |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions |
| AWS authentication from GitHub | GitHub OIDC and AWS IAM role |
| Load balancing | AWS Load Balancer Controller and Application Load Balancer |

The application uses `fortune`, `cowsay`, and Netcat. It listens on port `4499` inside the container.

## 3. GitHub Repository

**Repository:** `AryanV5314/Wisecow_App`  
**Branch:** `main`

### Repository files

The repository contains the application source, Docker build configuration, Kubernetes manifests, Terraform infrastructure configuration, and GitHub Actions workflows.

| File / directory | Purpose |
|---|---|
| `Dockerfile` | Builds the application container image |
| `.dockerignore` | Excludes unnecessary files from the Docker build context |
| `.github/workflows/` | Contains CI and CD workflow files |
| `k8s/` | Contains Kubernetes resource manifest files |
| `terraform/` | Contains Terraform infrastructure configuration |
| `README.md` | Project documentation |

The table identifies the project file areas; check the repository for the exact current filenames. The contents of Docker, YAML, and Terraform files are intentionally not included in this README.

## 4. High-Level Architecture

1. A developer pushes code changes to the `main` branch.
2. GitHub Actions runs the CI workflow.
3. CI builds the Docker image and pushes it to Docker Hub.
4. After successful CI completion, the CD workflow is triggered.
5. GitHub Actions obtains temporary AWS credentials through GitHub OIDC and the configured IAM deployment role.
6. The deployment workflow updates the Kubernetes workload in the EKS cluster.
7. Kubernetes performs a rolling update of the application pods.
8. The Kubernetes Service provides internal access to the application pods.
9. The Kubernetes Ingress is handled by the AWS Load Balancer Controller, which provisions or manages an Application Load Balancer.
10. The Application Load Balancer accepts HTTP traffic on port `80` and forwards it to the Kubernetes application targets.

### Request flow

`User → Application Load Balancer (HTTP :80) → Kubernetes Ingress → Kubernetes Service → Wisecow Pods`

**Current access scope:** The load balancer is configured for HTTP access on port `80`. HTTPS/TLS certificate configuration and custom-domain DNS configuration are not part of the completed project setup described here.

## 5. AWS Configuration

| Setting | Value / documented configuration |
|---|---|
| AWS Region | `ap-south-1` |
| AWS account | `058283627964` |
| EKS cluster | `wisecow-eks-prod` |
| Kubernetes namespace | `wisecow` |
| VPC CIDR | `10.0.0.0/16` |
| Public subnet CIDRs in documented design | `10.0.101.0/24`, `10.0.102.0/24` |
| Availability Zones in documented design | `ap-south-1a`, `ap-south-1b` |
| Node group name | `wisecow-eks-prod-ng` |
| Docker Hub image | `aryanvaishnani5341/wisecow` |
| Application container port | `4499` |
| Kubernetes Service port | `80` |
| Load Balancer listener | HTTP port `80` |

Some infrastructure values above come from the previously documented Terraform design and have not been live-verified in this README. Confirm current values in Terraform and AWS before treating them as the current deployed state.

### AWS resources used in the project

- Amazon VPC and subnets
- Internet Gateway and public routing resources in the documented network design
- Amazon EKS cluster
- EKS managed node group
- EKS access entries
- AWS IAM roles and policies
- AWS Load Balancer Controller
- Application Load Balancer and target group

The AWS Load Balancer Controller requires its own IAM permissions and role. The exact controller role name and ARN were not confirmed in the available project notes.

## 6. IAM Roles and Policies

The project documentation identifies three primary IAM roles.

### 6.1 `Wisecow-EKS-Cluster-Role`

**Purpose:** Allows the Amazon EKS control plane to manage AWS resources on behalf of the cluster.

- Trusted service: `eks.amazonaws.com`
- Attached policy: `AmazonEKSClusterPolicy`

### 6.2 `Wisecow-EKS-Node-Role`

**Purpose:** Allows EC2 worker nodes to join and operate in the EKS cluster and retrieve container images.

- Trusted service: `ec2.amazonaws.com`
- Attached policies:
  - `AmazonEKSWorkerNodePolicy`
  - `AmazonEC2ContainerRegistryPullOnly`
  - `AmazonEKS_CNI_Policy`

### 6.3 `Wisecow-GitHubActions-Deploy`

**Purpose:** Allows GitHub Actions to access AWS without storing long-lived AWS access keys in GitHub.

- Trusted identity provider: `token.actions.githubusercontent.com`
- OIDC audience: `sts.amazonaws.com`
- Repository: `AryanV5314/Wisecow_App`
- Deployment branch: `main`
- Customer-managed policy: `Wisecow-EKS-Deploy-Policy`
- Documented AWS permissions include:
  - `eks:DescribeCluster`
  - `eks:ListClusters`

The GitHub Actions role also requires Kubernetes authorization through an EKS access entry or another supported EKS authentication mechanism. The documented initial setup used an EKS access entry with `AmazonEKSClusterAdminPolicy` at cluster scope.

**Security recommendation:** Cluster-admin access is broad. A production deployment should use the minimum Kubernetes permissions required by the deployment workflow.

### IAM permissions and Kubernetes permissions

These are two separate authorization layers:

- IAM permissions allow the workflow to call AWS APIs, such as `eks:DescribeCluster`.
- EKS access configuration authorizes the IAM principal to authenticate to the cluster and perform Kubernetes operations.

Successfully assuming the AWS role does not automatically guarantee permission to update Kubernetes resources.

### IAM user and access-key approach

The documented CI/CD setup uses GitHub OIDC to assume `Wisecow-GitHubActions-Deploy`. It does not require a dedicated IAM user or long-lived AWS access keys for GitHub Actions.

For local Terraform execution, the AWS identity configured on the developer machine is separate. Check it using:

```powershell
aws sts get-caller-identity
```

Never commit access keys, secret keys, passwords, or other credentials to the GitHub repository.

## 7. GitHub Actions Settings

Open:

**GitHub → `AryanV5314/Wisecow_App` → Settings → Secrets and variables → Actions**

### 7.1 Repository secrets

| Secret name | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username used by the CI workflow |
| `DOCKERHUB_TOKEN` | Docker Hub access token used to authenticate image pushes |
| `AWS_ROLE_ARN` | ARN of the `Wisecow-GitHubActions-Deploy` IAM role assumed through OIDC |

Enter the actual values in GitHub Secrets. Secret values are not reproduced in this README and must not be committed to source control.

### 7.2 Repository variables

| Variable name | Value |
|---|---|
| `AWS_REGION` | `ap-south-1` |
| `EKS_CLUSTER_NAME` | `wisecow-eks-prod` |

These non-secret values are configured under **Settings → Secrets and variables → Actions → Variables**.

### 7.3 GitHub Actions workflow files

The project uses:
- A CI workflow to build and push the Docker image.
- A CD workflow to deploy the image to Amazon EKS after successful CI.

The workflow files are located in `.github/workflows/`. Refer to the actual repository for their exact filenames and implementation. Their YAML contents are intentionally not included here.

## 8. Docker Hub Configuration

| Setting | Value |
|---|---|
| Docker Hub username | `aryanvaishnani5341` |
| Image repository | `wisecow` |
| Full image name | `aryanvaishnani5341/wisecow` |
| Image tag | Git commit SHA in the documented CI design |

The Docker Hub token is stored in GitHub as `DOCKERHUB_TOKEN`. Do not publish the token in documentation, workflow logs, or source control.

## 9. Kubernetes Resources

The application resources are deployed in the `wisecow` namespace.

| Resource | Name | Purpose |
|---|---|---|
| Namespace | `wisecow` | Isolates the application's Kubernetes resources |
| Deployment | `wisecow` | Manages the application pods; documented design uses 2 replicas |
| Service | `wisecow` | Provides internal access using ClusterIP |
| Ingress | `wisecow-ingress` | Defines HTTP routing through the AWS Load Balancer Controller |

The documented Deployment uses a rolling-update strategy. The Service maps port `80` to container port `4499`.

### Useful verification commands

```powershell
kubectl get nodes
kubectl get namespaces
kubectl get all -n wisecow
kubectl get deployment wisecow -n wisecow
kubectl get pods -n wisecow -o wide
kubectl get service wisecow -n wisecow
kubectl get ingress wisecow-ingress -n wisecow
kubectl rollout status deployment/wisecow -n wisecow
```

## 10. Application Load Balancer – HTTP Port 80

The AWS Load Balancer Controller integrates Kubernetes Ingress with an AWS Application Load Balancer.

### Current load balancer access

- Listener protocol: HTTP
- Listener port: `80`
- Traffic destination: Kubernetes application targets through the Ingress and Service
- Application container port: `4499`

### Traffic flow

1. A client sends an HTTP request to the Application Load Balancer on port `80`.
2. The ALB listener forwards the request according to its routing rules.
3. The Ingress routes the request to the Kubernetes Service.
4. The Service forwards traffic to a healthy Wisecow pod on port `4499`.

### Not included in the completed setup

- ACM certificate request or validation
- HTTPS listener on port `443`
- TLS certificate attachment
- HTTP-to-HTTPS redirection
- Custom-domain DNS records or DNS routing

Therefore, this project setup should be documented as HTTP access through the ALB on port `80`, not as an HTTPS or custom-domain deployment.

### Verification commands

```powershell
kubectl get ingress wisecow-ingress -n wisecow
kubectl describe ingress wisecow-ingress -n wisecow
```

Use the ALB address shown by the Ingress to test HTTP access:

```powershell
curl.exe -I http://YOUR_ALB_DNS_NAME
```

Replace `YOUR_ALB_DNS_NAME` with the actual ALB DNS name shown in the cluster.

## 11. Terraform and Infrastructure Management

Terraform is used to define and provision the AWS infrastructure. The documented setup used local Terraform state; a remote backend was not established in the available project notes.

Typical commands:

```powershell
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
terraform output
terraform state list
```

Review the plan before applying infrastructure changes. Do not run `terraform destroy` against a shared or production environment unless the impact is understood and destruction is intended.

### Infrastructure checks

- Confirm the EKS cluster is `ACTIVE`.
- Confirm the managed node group is `ACTIVE`.
- Confirm worker nodes are registered and `Ready`.
- Confirm the VPC and subnet IDs match the current Terraform outputs.
- Confirm EKS endpoint access is appropriately restricted.
- Confirm the AWS Load Balancer Controller is running and has the required IAM permissions.
- Confirm the Ingress has an ALB hostname.
- Confirm the ALB listener is HTTP port `80` and its target group targets are healthy.

### Node group troubleshooting note

A previous node group creation attempt using `t3.medium` failed with an AWS `InvalidParameterCombination` error related to instance-type eligibility. The final/current node group status and instance type were not confirmed in the available notes.

Check the node group:

```powershell
aws eks describe-nodegroup `
  --cluster-name wisecow-eks-prod `
  --nodegroup-name wisecow-eks-prod-ng `
  --region ap-south-1 `
  --query "nodegroup.{status:status,instanceTypes:instanceTypes,issues:health.issues}" `
  --output json
```

Choose an instance type after checking account eligibility, regional availability, workload requirements, and cost.

## 12. Deployment Verification and Troubleshooting

### Check the active AWS identity

```powershell
aws sts get-caller-identity
```

### Update local kubeconfig

```powershell
aws eks update-kubeconfig --region ap-south-1 --name wisecow-eks-prod
```

### Check cluster and application state

```powershell
kubectl get nodes
kubectl get pods -n wisecow
kubectl describe deployment wisecow -n wisecow
kubectl describe pods -n wisecow
kubectl get events -n wisecow --sort-by=.metadata.creationTimestamp
```

### Common troubleshooting areas

| Issue | What to check |
|---|---|
| GitHub cannot assume the AWS role | OIDC provider, role trust policy, repository/branch subject, and `AWS_ROLE_ARN` secret |
| AWS role assumption works but Kubernetes access fails | EKS access entry and Kubernetes authorization |
| Image pull fails | Docker Hub repository, image tag, and image-pull configuration |
| No worker nodes appear | Managed node group status, subnet configuration, node IAM role, and EC2 capacity/eligibility |
| Ingress has no ALB hostname | AWS Load Balancer Controller health, IAM permissions, Ingress events, and subnet tags |
| ALB targets are unhealthy | Service selector, target port, pod readiness, health-check path, and security groups |
| HTTP request fails | ALB listener on port `80`, Ingress rules, target group health, Service endpoints, and pod status |

## 13. Security Practices

- Use GitHub OIDC instead of long-lived AWS access keys for CI/CD.
- Store Docker Hub tokens and AWS role ARN in GitHub Secrets.
- Never commit credentials, private keys, tokens, or `.env` files.
- Restrict EKS public endpoint access to trusted IP ranges where possible.
- Avoid broad cluster-admin access for deployment automation; use least privilege.
- Use a dedicated IAM role for the AWS Load Balancer Controller.
- Review Terraform plans before applying infrastructure changes.
- Keep application containers running as a non-root user.
- Use immutable image tags such as Git commit SHAs for traceable deployments.
- Review Kubernetes events and GitHub Actions logs when diagnosing deployment failures.
- Remember that the current ALB access described here is HTTP on port `80`; it does not provide TLS encryption.

## 14. Configuration Summary

| Category | Name / value |
|---|---|
| GitHub repository | `AryanV5314/Wisecow_App` |
| Git branch | `main` |
| AWS Region | `ap-south-1` |
| EKS cluster | `wisecow-eks-prod` |
| Kubernetes namespace | `wisecow` |
| Deployment | `wisecow` |
| Service | `wisecow` |
| Ingress | `wisecow-ingress` |
| Docker Hub image | `aryanvaishnani5341/wisecow` |
| Application port | `4499` |
| Kubernetes Service port | `80` |
| ALB listener | HTTP `80` |
| GitHub secrets | `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `AWS_ROLE_ARN` |
| GitHub variables | `AWS_REGION`, `EKS_CLUSTER_NAME` |
| Cluster IAM role | `Wisecow-EKS-Cluster-Role` |
| Node IAM role | `Wisecow-EKS-Node-Role` |
| GitHub deployment role | `Wisecow-GitHubActions-Deploy` |
| GitHub deployment policy | `Wisecow-EKS-Deploy-Policy` |

## 15. Final Notes

This README is a project configuration guide based on the project details documented so far. It is not a live inventory of the AWS account or GitHub repository. Verify infrastructure values and exact repository filenames against the current Terraform code, AWS Console, and GitHub repository.

No secret values are included. No Dockerfile, GitHub Actions YAML, Kubernetes YAML, or Terraform source code is reproduced. The repository file names and directories are referenced for navigation only.

The documented application entry point is the Application Load Balancer using HTTP on port `80`. ACM certificate setup, HTTPS/TLS, and custom-domain DNS configuration are not included.

