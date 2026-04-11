# Week 13 Submission

## Overview

This assignment sets up one Ubuntu 22.04 VM on GCP, registers it as a self-hosted Azure DevOps agent by using a Personal Access Token, and validates the setup through a pipeline that runs on the self-hosted pool.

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
export AZDO_POOL="SelfHostedPool"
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