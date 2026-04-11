# Terraform EC2 Example

This folder creates a single EC2 instance in your default VPC using Terraform.

## What it creates

- One Amazon Linux 2023 EC2 instance
- One security group
- A public IP for the instance

SSH is closed by default. To allow SSH, set `allowed_ssh_cidr_blocks` in your `terraform.tfvars`.

## Prerequisites

- Terraform installed
- AWS credentials configured, for example with `aws configure`
- A default VPC in the target AWS region

## Files

- `versions.tf`: Terraform and AWS provider setup
- `main.tf`: EC2 instance, default VPC/subnet lookup, and security group
- `variables.tf`: Inputs you can customize
- `outputs.tf`: Useful values after apply
- `terraform.tfvars.example`: Example variable values

## Usage

1. Move into this directory:

```bash
cd Week-10/terraform-ec2
```

2. Copy the example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

3. Edit `terraform.tfvars` with your values.

4. Initialize Terraform:

```bash
terraform init
```

5. Preview the changes:

```bash
terraform plan
```

6. Create the instance:

```bash
terraform apply
```

7. Clean up when finished:

```bash
terraform destroy
```

## Notes

- `key_name` must refer to an existing EC2 key pair in AWS if you want SSH access.
- If your account or region does not have a default VPC, Terraform will fail until you provide networking resources separately.
- `t3.micro` may incur costs depending on your AWS account and free-tier eligibility.