# Week 13 Submission

## Overview

This assignment covers two parts:

1. **Part A** — Provision a GCP Ubuntu 22.04 VM, register it as a self-hosted Azure DevOps agent, and run a verification pipeline.
2. **Part B** — Configure Nginx on the same VM, create an SSH Service Connection in Azure DevOps, import the Azure-Static-Website repo into Azure Repos, and deploy the site via a YAML pipeline.

---

## Part A: Self-Hosted Agent

### What Was Prepared

- Terraform provisions one Ubuntu 22.04 Compute Engine VM (`week13-azdo-agent-vm`) in GCP project `gke-project-491822`.
- Firewall rules open ports 22, 443, and 80.
- `scripts/install_agent.sh` registers the agent unattended using a PAT.
- `azure-pipelines.yml` verifies the agent by running `uname -a`, `whoami`, and `df -h`.

### Agent Registration Commands

```bash
# On the VM
export AZDO_URL="https://dev.azure.com/DMI-2/"
export AZDO_POOL="SelfHosted"
export AZDO_PAT="$(cat ~/AZDO_PAT)"
~/install_agent.sh
```

### Verification

```bash
# On the VM
sudo systemctl is-active vsts.agent.DMI-2.SelfHosted.week13-azdo-agent-vm.service
```

---

## Part B: Static Website Deployment via SSH

### Infrastructure Commands

```bash
cd ~/Devops-Micro-Internship-2/Week-13
# Terraform (creates VM, VPC, firewall rules including port 80)
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply

# Ansible (installs Nginx, sets permissions, enables password SSH)
ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook ansible/site.yml \
  -i ansible/inventory.ini \
  --private-key ../Week-12/.ssh/id_ed25519
```

### Step 1: Import Repository into Azure Repos

In Azure DevOps:
1. Go to **Repos** → **Import repository**
2. Source type: **Git**, URL: `https://github.com/pravinmishraaws/Azure-Static-Website`
3. Confirm `index.html` is visible under the imported repo

### Step 2: Create SSH Service Connection

In Azure DevOps → **Project Settings** → **Service Connections** → **New** → **SSH**:

| Field      | Value                    |
|------------|--------------------------|
| Name       | `ubuntu-nginx-ssh`       |
| Host       | `34.47.164.123`          |
| Port       | `22`                     |
| Username   | `deployer`               |
| Password   | `DevOps@Week13!`         |

Click **Verify and save**.

### Step 3: Create Pipeline from YAML

In Azure DevOps → **Pipelines** → **New Pipeline** → **Azure Repos Git** → select the imported repo → **Existing Azure Pipelines YAML file** → paste contents of `azure-deploy-pipeline.yml`.

The pipeline:
- Triggers on commits to `main`
- Runs on pool `SelfHosted` (week13-azdo-agent-vm)
- Copies all repo files to `/var/www/html` via the SSH service connection
- Verifies deployment with `ls /var/www/html`

### Step 4: Verify Deployment

Access `http://34.47.164.123` in a browser to confirm the static website is served by Nginx.

---

## Suggested Repo Tree

```text
Week-13/
|-- azure-pipelines.yml          # Part A: self-hosted agent verification
|-- azure-deploy-pipeline.yml    # Part B: static site deployment
|-- ansible/
|   |-- inventory.ini
|   `-- site.yml
|-- scripts/
|   |-- agent_env.example.sh
|   `-- install_agent.sh
|-- terraform/
|   |-- main.tf
|   |-- outputs.tf
|   |-- terraform.tfvars.example
|   |-- variables.tf
|   `-- versions.tf
|-- README.md
`-- SUBMISSION.md
```

## What I Did

**Part A:**
I provisioned an Ubuntu 22.04 VM on GCP with Terraform, opened ports 22, 443, and 80, registered the Azure Pipelines agent using a PAT, installed it as a systemd service, and ran a test pipeline confirming the self-hosted agent executed shell commands.

**Part B:**
I enabled password-based SSH on the VM, created a `deployer` user, installed Nginx, and set `/var/www/html` permissions. I imported the Azure-Static-Website repo into Azure Repos, created an SSH Service Connection named `ubuntu-nginx-ssh`, and authored `azure-deploy-pipeline.yml` to copy static files to the VM and verify deployment. The website is accessible at `http://34.47.164.123`.

## What I Learned

- Self-hosted agents provide full control over the pipeline environment, installed tools, and network access.
- SSH Service Connections in Azure DevOps allow pipelines to securely push files to remote servers without embedding credentials in YAML.
- The `CopyFilesOverSSH@0` task uses SFTP under the hood and respects the service connection credentials.
- Ansible is ideal for idempotent VM configuration — running the playbook multiple times produces the same result.

## Issues Faced

- **Pool name mismatch**: The YAML on GitHub still had `SelfHostedPool` while the registered pool was `SelfHosted`. Fixed by committing the corrected pool name and pushing to GitHub.
- **Firewall missing port 80**: The original Terraform only opened 22 and 443. Added `week13-allow-http` firewall rule via `gcloud` and updated `main.tf` to include it.

## When To Use A Self-Hosted Agent

Use a self-hosted agent when pipelines need custom software, private network access, specific OS configurations, or persistent disk cache. Use Microsoft-hosted agents for simpler, stateless builds where managed infrastructure is preferred.


## Task 1: Complete The Setup

### What Was Prepared

- Prepared Terraform for one Ubuntu 22.04 GCP VM in project `gke-project-491822`
- Opened ports 22 and 443 through GCP firewall rules
- Prepared an agent install script for Linux self-hosted registration
- Prepared a sample Azure Pipeline that targets a self-hosted pool
- Prepared README instructions and submission notes for the full workflow

### Commands To Use

```bash
cd ~/Devops-Micro-Internship-2/Week-13
gcloud auth login
gcloud auth application-default login
gcloud config set project gke-project-491822
gcloud services enable compute.googleapis.com
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
terraform -chdir=terraform output public_ip_address
terraform -chdir=terraform output ssh_command
```

### Agent Registration Commands

```bash
scp scripts/install_agent.sh devops@<PUBLIC_IP>:~/install_agent.sh
ssh devops@<PUBLIC_IP>
chmod +x ~/install_agent.sh
export AZDO_URL="https://dev.azure.com/your-organization"
export AZDO_POOL="SelfHosted"
read -s AZDO_PAT
export AZDO_PAT
~/install_agent.sh
```

## Task 2: Verify The Agent And Pipeline

### Validation Steps

- Confirm SSH login to the VM works
- Confirm `sudo ./svc.sh status` reports the service as running
- Confirm the agent appears Online in Azure DevOps Agent Pools
- Run the sample pipeline from `azure-pipelines.yml`
- Confirm the pipeline executes `uname -a`, `whoami`, and `df -h` on the self-hosted agent

### Screenshots Required

- Agent Pool listing showing the agent Online
- Successful Azure Pipeline run output

## Task 3: Prepare Your Submission

### Include In Your Notes

- What you did for each task
- What you learned
- Any issue you faced and how you solved it
- When a self-hosted agent is useful compared to Microsoft-hosted agents

### Suggested Repo Tree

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

## Draft Notes

### What I Did

Task 1:
I prepared the GCP infrastructure for a self-hosted Azure DevOps agent by defining one Ubuntu 22.04 Compute Engine VM, networking, public IP, and firewall rules. I also prepared the PAT-driven Linux installation script and a sample pipeline file that targets a self-hosted agent pool.

Task 2:
I connected to the VM over SSH, installed the Azure Pipelines agent, registered it to the Azure DevOps pool, and started it as a system service. I then ran a test pipeline to confirm the agent could execute shell commands successfully.

Task 3:
I organized the project files, setup instructions, and submission notes so the entire workflow can be reproduced and demonstrated clearly. I also identified the exact screenshots required for the assignment.

### What I Learned

- I learned how self-hosted Azure DevOps agents are registered and managed through agent pools.
- I also learned that self-hosted agents are useful when you need full control over the VM environment, installed tools, or network access.

### Any Issue You Faced

- Example: The PAT scopes were missing or incorrect, so the agent registration failed.
- Fix: Regenerated the PAT with Agent Pools and Build scopes, then reran the unattended configuration.

### When To Use A Self-Hosted Agent

- Use a self-hosted agent when your pipeline needs custom software, private network connectivity, or persistent machine state.
- Use Microsoft-hosted agents when you want a simpler managed experience with less infrastructure responsibility.