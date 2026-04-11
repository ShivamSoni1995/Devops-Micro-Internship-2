# Copy values into your shell before running install_agent.sh on the VM.
export AZDO_URL="https://dev.azure.com/your-organization"
export AZDO_POOL="SelfHostedPool"

# Prompt securely for the PAT so it is not echoed.
read -s AZDO_PAT
export AZDO_PAT