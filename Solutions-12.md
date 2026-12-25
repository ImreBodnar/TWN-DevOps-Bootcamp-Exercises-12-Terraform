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
```

**After the `vpc.tf` file which uses the VPC module:**

```hcl
```

**The next is `eks-cluster.tf` file which uses the EKS module:**

```hcl
```

**Of course there is a `terraform.tfvars` file which holds the variables.**
**That file could look like this:**

```hcl
```

**Let's initialize this project!**
**The `terraform init` command downloads the AWS provider and the necessary modules.**
**The `terraform apply --auto-approve` command then creates the desired infrastructure in AWS.**

```bash
terraform init

terraform apply --auto-approve
```

**After Terraform executed its task I can update my kubeconfig:**

```bash
aws eks update-kubeconfig --name twn-e12-eks-cluster --region eu-north-1
```

> Important! I installed AWS CLI and KubeCTL tools in the previous exercises.
