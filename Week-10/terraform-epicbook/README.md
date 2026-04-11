# Terraform EpicBook AWS Stack

This folder provisions the AWS infrastructure needed for the EpicBook app:

- One VPC (`10.0.0.0/16`)
- One public subnet for EC2 (`10.0.1.0/24`)
- Two private subnets for RDS (`10.0.2.0/24`, `10.0.3.0/24`)
- Internet Gateway and public route table
- EC2 Ubuntu 22.04 instance with bootstrap packages
- RDS MySQL instance in private subnets
- Generated EC2 key pair saved locally as a PEM file

## Why there are two private subnets

AWS RDS subnet groups need subnets in at least two Availability Zones. The original task listed one private subnet, so this Terraform stack adds a second private subnet to make RDS deployable.

## Files

- `epicbook.txt`: App installation and troubleshooting guide
- `versions.tf`: Terraform and provider setup
- `variables.tf`: Input variables
- `main.tf`: AWS infrastructure resources
- `outputs.tf`: Connection and deployment outputs
- `user_data.sh.tpl`: EC2 bootstrap script
- `terraform.tfvars.example`: Example values to copy into `terraform.tfvars`

## Usage

1. Move into this folder:

```bash
cd Week-10/terraform-epicbook
```

2. Copy the sample variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

3. Edit `terraform.tfvars` and set a strong `db_password`.

4. Initialize Terraform:

```bash
terraform init
```

5. Review the plan:

```bash
terraform plan
```

6. Create the infrastructure:

```bash
terraform apply
```

7. View the important outputs:

```bash
terraform output ec2_public_ip
terraform output rds_endpoint
terraform output ssh_command
terraform output ssh_private_key_path
```

## What Terraform bootstraps on EC2

The `user_data` script updates the server and installs:

- `nodejs`
- `npm`
- `git`
- `nginx`
- `mysql-client`

It also clones the EpicBook repository into `/home/ubuntu/theepicbook`.

## Manual EpicBook deployment after apply

The app deployment is intentionally left for the next step, as you requested. Use `epicbook.txt` together with these Terraform outputs.

After SSHing to EC2:

```bash
cd /home/ubuntu/theepicbook
npm install
```

Update the app DB config to point at the RDS endpoint and credentials from Terraform outputs.

Import the SQL files from the EC2 instance using the RDS endpoint, for example:

```bash
mysql -h <rds-endpoint> -u <db-username> -p <db-name> < db/BuyTheBook_Schema.sql
mysql -h <rds-endpoint> -u <db-username> -p <db-name> < db/author_seed.sql
mysql -h <rds-endpoint> -u <db-username> -p <db-name> < db/books_seed.sql
```

Then start the Node app and configure Nginx to proxy to `localhost:8080` as described in `epicbook.txt`.

## Notes

- This stack creates real AWS resources that can incur charges.
- The generated PEM file and Terraform state are sensitive. Keep them private.
- HTTP and SSH default to `0.0.0.0/0` for demo convenience; tighten those CIDRs before using this outside a lab.
- End-to-end application testing still depends on the manual EpicBook deployment and database import steps after the infrastructure is created.