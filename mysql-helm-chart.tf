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