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