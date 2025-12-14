# Actlys Infrastructure

Ansible playbooks for managing Actlys staging and production servers.

## Project Overview

This repository manages server infrastructure for Actlys using Ansible. It handles deployment and configuration of:
- Web servers (nginx, PHP)
- Backend services (MySQL, Redis)
- Supporting services (Xvfb, VNC)

Separate inventories for staging and production environments.

## Setup

1. Create and activate Python virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate
```

2. Install Python dependencies:
```bash
pip install ansible
```

3. Install Ansible Galaxy requirements:
```bash
ansible-galaxy install -r requirements.yml
```

4. Set up vault password file (ask team for password):
```bash
echo "your-vault-password" > .vault_pass
```

## Usage

Run `make help` to see all available commands.

Common commands:
```bash
# Staging
make stg-deploy          # Deploy to staging
make stg-check           # Dry-run staging changes
make stg-diff            # Preview staging changes
make stg-webservers      # Deploy staging webservers only
make stg-backends        # Deploy staging backends only

# Production
make prod-deploy         # Deploy to production
make prod-check          # Dry-run production changes
make prod-diff           # Preview production changes
make prod-webservers     # Deploy production webservers only
make prod-backends       # Deploy production backends only
```

## Passwords

View encrypted passwords:
```bash
ansible-vault view inventories/stg/vars/secrets.yml
ansible-vault view inventories/prod/vars/secrets.yml
```

Edit encrypted passwords:
```bash
ansible-vault edit inventories/stg/vars/secrets.yml
ansible-vault edit inventories/prod/vars/secrets.yml
```

## FAQ

**Where are server IPs defined?**
In `inventories/{env}/hosts.ini`

**How do I add a new server?**
Add it to the appropriate hosts.ini file and group_vars.

**What if deployment fails?**
Check the error message, run with `-vvv` for verbose output, or use `make {env}-check` to preview changes.

**How do I deploy only specific roles?**
Use `--tags` flag: `ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --tags nginx`
