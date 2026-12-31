# Solutions for Exercises 12 - Infrastructure as Code with Terraform

## Exercise 1

**At first I installed Terraform to my virtual machine (Linux Mint):**

```bash
# Install Terraform.
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update
sudo apt install terraform

# Verify installation.
terraform -v
```

**Let's clone the repository I created for this project.**

```bash
git clone https://github.com/ImreBodnar/TWN-DevOps-Bootcamp-Exercises-12-Terraform.git

cd ~/Repositories/TWN-DevOps-Bootcamp-Exercises-12-Terraform/
```

**I created some Terraform files for this exercise.**

**The first is `providers.tf` file which uses the AWS provider:**

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}
```

**After the `vpc.tf` file which uses the VPC module:**

```hcl
provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available_azs" {}

module "twn-e12-vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.vpc_name
  cidr = var.vpc_cidr_block

  azs             = data.aws_availability_zones.available_azs.names
  private_subnets = var.private_subnet_cidr_blocks
  public_subnets  = var.public_subnet_cidr_blocks

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_vpn_gateway   = true

  tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }
  public_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/elb"                    = 1
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }
  private_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/internal-elb"           = 1
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }
}
```

**The next is `eks-cluster.tf` file which uses the EKS module:**

```hcl
module "twn-e12-eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = var.cluster_name
  kubernetes_version = "1.36"

  vpc_id     = module.twn-e12-vpc.vpc_id
  subnet_ids = module.twn-e12-vpc.private_subnets

  endpoint_public_access                   = true
  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    aws-ebs-csi-driver = {
      pod_identity_association = [{
        role_arn        = module.twn-eks-pod-identity.iam_role_arn
        service_account = "ebs-csi-controller-sa"
      }]
    }
  }

  eks_managed_node_groups = {
    node_group = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = [var.instance_type]

      min_size     = var.minimum_size
      max_size     = var.maximum_size
      desired_size = var.desired_size

      tags = {
        Name        = "twn-e12"
        Terraform   = "true"
        Environment = var.environment_name
        TwnExercise = "12"
      }
    }
  }

  fargate_profiles = {
    profile = {
      name      = "twn-e12-fargate-profile"
      selectors = [{ namespace = "twn-e12-fargate" }]
    }
  }

  tags = {
    Terraform   = "true"
    Environment = var.environment_name
    TwnExercise = "12"
  }
}

module "twn-eks-pod-identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "~> 2.9"

  name                      = "twn-e12-ebs-csi"
  attach_aws_ebs_csi_policy = true

  tags = {
    Terraform   = "true"
    Environment = var.environment_name
    TwnExercise = "12"
  }
}
```

**Of course there is a `variables.tf` file which defines the variables.**

```hcl
variable "aws_region" {
  type    = string
  default = "eu-central-1"
}
variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}
variable "private_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}
variable "public_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}
variable "vpc_name" {
  type    = string
  default = "eks-vpc"
}
variable "cluster_name" {
  type    = string
  default = "eks-cluster"
}
variable "environment_name" {
  type    = string
  default = "TEST"
}
variable "instance_type" {
  type    = string
  default = "t3.small"
}
variable "minimum_size" {
  type    = number
  default = 1
}
variable "maximum_size" {
  type    = number
  default = 3
}
variable "desired_size" {
  type    = number
  default = 1
}
variable "mysql_root_password" {
  type      = string
  sensitive = true
}
variable "mysql_password" {
  type      = string
  sensitive = true
}
```

**My current settings are in the `terraform.tfvars` file:**

```text
aws_region       = "eu-north-1"
vpc_name         = "twn-e12-vpc"
cluster_name     = "twn-e12-eks-cluster"
environment_name = "DEV"
instance_type    = "t3.medium"
desired_size     = 3
```

**The next file is `mysql-helm-chart.tf` which defines a MySql Helm Chart release:**

```hcl
provider "helm" {
  kubernetes = {
    host                   = module.twn-e12-eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.twn-e12-eks.cluster_certificate_authority_data)
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks", "get-token", "--cluster-name", module.twn-e12-eks.cluster_name, "--region", var.aws_region
      ]
    }
  }
}

resource "helm_release" "mysql" {
  name             = "twn-e12-mysql"
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "mysql"
  version          = "14.0.3"
  namespace        = "mysql"
  create_namespace = true
  timeout          = 600

  values = [
    file("${path.module}/mysql-helm-values.yaml")
  ]

  set_sensitive = [
    {
      name  = "auth.rootPassword"
      value = var.mysql_root_password
      type  = "string"
    },
    {
      name  = "auth.password"
      value = var.mysql_password
      type  = "string"
    }
  ]

  depends_on = [module.twn-e12-eks]
}
```

**Here is the MySql Helm Chart settings in `mysql-helm-values.yaml` file:**

```yaml
global:
  security:
    allowInsecureImages: true
image:
  registry: docker.io
  repository: bitnamilegacy/mysql
architecture: replication
auth:
  database: "java-app-db"
  username: "imre"
primary:
  persistence:
    enabled: true
    storageClass: gp2
    accessModes: ["ReadWriteOnce"]
    size: 2Gi
  resources:
    requests:
      cpu: 250m
      memory: 512Mi
    limits:
      memory: 1Gi
secondary:
  replicaCount: 2
  persistence:
    enabled: true
    storageClass: gp2
    accessModes: ["ReadWriteOnce"]
    size: 2Gi
  resources:
    requests:
      cpu: 250m
      memory: 512Mi
    limits:
      memory: 1Gi
```

**And also I have a `secrets.auto.tfvars` file to hold the `mysql_root_password` and `mysql_password` values.**

**Both `.tfvars` files are excluded by `.gitignore`.**

**Let's initialize this project!**
**The `init` command downloads the required providers and modules.**
**The `apply` command then creates the desired infrastructure in AWS.**

```bash
terraform init

terraform apply --auto-approve
```

**After Terraform executed its task I can update my kubeconfig:**

```bash
aws eks update-kubeconfig --name twn-e12-eks-cluster --region eu-north-1
```

> Important! I installed AWS CLI and KubeCTL tools in the previous exercises.

**I used these commands to verify the existence of all components:**

```bash
kubectl get node
kubectl get pod -n kube-system
kubectl get pod -n mysql
helm list -n mysql
eksctl get fargateprofile --cluster twn-e12-eks-cluster
```

**The results of those commands:**

![The result fo those commands.](Exercise-1-The-Cluster-Components.jpg)

**To destroy the entire cluster with its all component I used these steps:**

```bash
terraform destroy -target=helm_release.mysql --auto-approve
kubectl delete pvc --all -n mysql # To make sure all the PVCs and PVs are deleted.
terraform destroy --auto-approve
```

## Exercise 2

**Firstly I created a new S3 bucket named `twn-e12-tf-bucket` in AWS Console.**

![The new s3 bucket.](Exercise-2-The-New-S3-Bucket.jpg)

**Secondly I added a definition for backend for S3 to the start of the `VPC.tf`:**

```hcl
terraform {
  backend "s3" {
    bucket = "twn-e12-tf-bucket"
    key    = "twn-e12/state.tfstate"
    region = "eu-north-1"
  }
}
```

**After that I had to rerun again `init` and `apply` commands for this change.**
