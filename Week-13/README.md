# Week 13: Azure DevOps Self-Hosted Agent on GCP

## Goal

This assignment provisions one Ubuntu 22.04 VM on Google Cloud, registers it as a self-hosted Azure DevOps agent by using a Personal Access Token (PAT), and runs a test pipeline against that agent pool.

## Why GCP Was Chosen

This assignment allows either AWS or Azure for the VM, but this implementation uses GCP because the target project is `gke-project-491822` and the local Google Cloud CLI is already authenticated.

## Prerequisites

- Google Cloud CLI authenticated
- Application Default Credentials configured for Terraform
- Terraform installed
- SSH public key available at `../../Week-12/.ssh/id_ed25519.pub`
- Azure DevOps organization URL
- Azure DevOps Personal Access Token with:
  - Agent Pools: Read & manage
  - Build: Read & execute
- An agent pool created in Azure DevOps, for example `SelfHostedPool`

## Files In This Folder

```text
Week-13/
|-- azure-pipelines.yml
|-- scripts/
|   |-- agent_env.example.sh
|   `-- install_agent.sh
|-- terraform/
|   |-- .terraform.lock.hcl
|   |-- main.tf
|   |-- outputs.tf
|   |-- terraform.tfvars.example
|   |-- variables.tf
|   `-- versions.tf
|-- README.md
`-- SUBMISSION.md
```

## Step 1: Create The PAT

In Azure DevOps:

1. Go to User settings > Personal access tokens.
2. Create a new token.
3. Grant these scopes:
   - Agent Pools: Read & manage
   - Build: Read & execute
4. Store the PAT securely and do not commit it into the repository.

Official references:
- Azure Pipelines agents: https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/agents?tabs=browser&view=azure-devops
- Agent pools: https://learn.microsoft.com/en-us/azure/devops/pipelines/agents/pools-queues?view=azure-devops&viewFallbackFrom=vsts

## Step 2: Create The Agent Pool

In Azure DevOps:

1. Open Organization settings.
2. Open Agent pools.
3. Create a pool named `SelfHostedPool` or another name of your choice.

If you change the pool name, update it in:
- `scripts/agent_env.example.sh`
- `azure-pipelines.yml`

## Step 3: Provision The VM On GCP

Make sure the Google APIs and credentials are ready:

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project gke-project-491822
gcloud services enable compute.googleapis.com
```

The `terraform/terraform.tfvars` file in this workspace is already set for project `gke-project-491822`. You can adjust region, zone, or machine type if needed.

Deploy the VM:

```bash
cd ~/Devops-Micro-Internship-2/Week-13
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
terraform -chdir=terraform output public_ip_address
terraform -chdir=terraform output ssh_command
```

This creates:
- one custom VPC network
- one subnet
- firewall rules for ports 22 and 443
- one public IP
- one Ubuntu 22.04 Compute Engine VM

## Step 4: Install And Configure The Agent

Copy the installer to the VM and connect:

```bash
scp scripts/install_agent.sh devops@<PUBLIC_IP>:~/install_agent.sh
ssh devops@<PUBLIC_IP>
chmod +x ~/install_agent.sh
```

Inside the VM, set the Azure DevOps environment variables and run the installer:

```bash
export AZDO_URL="https://dev.azure.com/your-organization"
export AZDO_POOL="SelfHostedPool"
read -s AZDO_PAT
export AZDO_PAT
~/install_agent.sh
```

You can also use `scripts/agent_env.example.sh` as a reminder for the required environment variables.

The install script:
- installs dependencies
- downloads the latest Linux x64 Azure Pipelines agent package from the Microsoft agent GitHub releases
- runs `config.sh` in unattended PAT mode
- installs the agent as a systemd service with `svc.sh`
- starts the service and prints status

## Step 5: Verify The Setup

On the VM:

```bash
cd ~/azdo-agent
sudo ./svc.sh status
systemctl --no-pager status "$(systemctl list-units --type=service --all | awk '/vsts.agent/ {print $1; exit}')"
```

In Azure DevOps:
- open Organization settings > Agent pools > `SelfHostedPool`
- confirm the agent is listed as `Online`

## Step 6: Run The Test Pipeline

Create a pipeline using `azure-pipelines.yml` in this folder. It runs:
- `uname -a`
- `whoami`
- `df -h`

The pipeline is configured to use:

```yaml
pool:
  name: SelfHostedPool
```

Update the pool name if you used a different one.

## Clean Up

After you capture screenshots and finish the assignment:

```bash
terraform -chdir=terraform destroy
```

Also remove the agent from Azure DevOps if you no longer need it.