# Terraform Infrastructure

Terraform configuration for AWS infrastructure. It provisions one Ubuntu 24.04 LTS
EC2 instance in `ap-south-1` and stores Terraform state in S3.

## Layout

```text
terraform-infrastructure/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── backend.tf
├── backend.hcl             # local backend settings; ignored by Git
├── terraform.tfvars        # local deployment inputs; ignored by Git
└── Jenkinsfile
```

## Before using the EC2 stack

Create the remote-state resources separately, before the first `terraform init`:

1. An S3 bucket with versioning enabled, public access blocked, and encryption on.
2. A DynamoDB table with a string partition key named `LockID`.
3. An IAM identity for Jenkins and local use with least-privilege access to the
   bucket, lock table, and EC2 resources.

The bucket and table must be in the region configured in `backend.hcl`. They cannot
be created by this stack because Terraform needs the backend before it can manage
resources. Never commit real backend configuration, credentials, state files, or
plans.

### DynamoDB locking note

This example uses the DynamoDB locking option you requested. HashiCorp currently
marks `dynamodb_table` locking as deprecated and says it will be removed in a future
minor Terraform release. For a new setup, prefer S3 native locking by switching to
`use_lockfile = true` in `backend.tf` and removing `dynamodb_table` from the backend
configuration. Do not configure both as a permanent solution.

## Local usage

Create `backend.hcl` with your actual S3 bucket name, region, and DynamoDB table
name. Create `terraform.tfvars` with `ssh_allowed_cidr` set to your trusted public
IPv4 address followed by `/32` and `key_pair_name` set to an existing EC2 key pair
in `ap-south-1`. Keep the corresponding private key on your local computer.
Both local files are ignored by Git.

The EC2 instance uses the root disk defined by the Ubuntu AMI. No extra EBS volume
or explicit root-volume settings are configured here.

Create the EC2 key pair from your Ubuntu terminal before planning. Use the same
name in `terraform.tfvars` and keep the private key file on your computer:

```bash
mkdir -p ~/.ssh
umask 077
aws ec2 create-key-pair --region ap-south-1 --key-name cloudarchitect-ubuntu --key-type rsa --key-format pem --query KeyMaterial --output text > ~/.ssh/cloudarchitect-ubuntu.pem
chmod 400 ~/.ssh/cloudarchitect-ubuntu.pem
```

After applying, connect using the `ssh_command` Terraform output, or run
`ssh -i ~/.ssh/cloudarchitect-ubuntu.pem ubuntu@<public_ip>`. Never share the
private key file.

```bash
terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

The EC2 security group allows SSH only from `ssh_allowed_cidr`. Use your current
public IP as a `/32` CIDR (for example, `203.0.113.10/32`). Do not open SSH to
`0.0.0.0/0`. For production, prefer Systems Manager Session Manager and remove
public SSH access.

Destroy the instance when it is no longer needed:

```bash
terraform destroy
```

Review the plan before applying or destroying. A plan can contain sensitive values;
do not publish it as an unrestricted Jenkins artifact.

## Jenkins setup

Create a Jenkins credential with ID `aws-terraform-credentials` and type **AWS
Credentials**, then use an agent labelled `docker-ci` with the Terraform CLI
available in its `PATH`. Configure the Pipeline job as **Pipeline script from SCM**
with Git branch `*/dev` and
script path `Jenkinsfile`. The pipeline validates and plans on push; applying is
limited to the `dev` branch and waits for a Jenkins approval.
After applying, it prints Terraform outputs for both EC2 instances, including their
public IPs and SSH commands, in the Jenkins build log.

Also add two Jenkins **Secret file** credentials: `terraform-backend-hcl` containing
the backend bucket/table settings and `terraform-tfvars` containing the deployment
inputs (including your actual SSH CIDR and EC2 key pair name). The pipeline uses the
AWS Credentials Binding plugin for the AWS credential. Do not put AWS keys in the
Jenkinsfile. Prefer short-lived role credentials or Jenkins OIDC federation where
available.
