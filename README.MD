# LEMP Stack Ansible Playbook

Automated deployment of a complete LEMP (Linux, Nginx, MySQL, PHP) stack with Redis on Debian-based systems.

Multi-environment infrastructure with separate staging and production configurations.

## Requirements
- Debian 11/12/13 or Ubuntu 20.04+
- Ansible 2.9+
- SSH access to target servers

## Quick Start

### One-Time Setup

1. **Install required Ansible collections**:
   ```bash
   ansible-galaxy collection install -r requirements.yml
   ```

2. **Configure server inventories**:
   - Edit staging hosts: `inventories/stg/hosts.ini`
   - Edit production hosts: `inventories/prod/hosts.ini`

3. **Set vault password** - Edit `.vault_pass.txt` with a strong password

4. **Configure secrets**:
   ```bash
   # Staging secrets
   ansible-vault edit inventories/stg/vars/secrets.yml

   # Production secrets (use different passwords!)
   ansible-vault edit inventories/prod/vars/secrets.yml
   ```

5. **Customize configuration** (optional):
   - Staging: Edit files in `inventories/stg/group_vars/`
   - Production: Edit files in `inventories/prod/group_vars/`

### Deploy

**Quick commands using Makefile**:
```bash
# See all available commands
make help

# Deploy to staging
make stg-deploy

# Check staging changes (dry-run)
make stg-check

# Show staging diff
make stg-diff

# Deploy to production
make prod-deploy
```

**Manual deployment**:
```bash
# Deploy all staging servers
ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml

# Deploy only staging webservers
ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --limit webservers

# Deploy only staging backends
ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --limit backends

# Deploy specific roles only
ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --tags nginx,php
```

## Makefile Commands

All available make targets:

```bash
make help              # Show all available commands

# Staging
make stg-deploy        # Deploy all staging servers
make stg-webservers    # Deploy staging webservers only
make stg-backends      # Deploy staging backends only
make stg-check         # Check staging servers (dry-run)
make stg-diff          # Show diff for staging servers
make stg-list          # List staging inventory

# Production
make prod-deploy       # Deploy all production servers
make prod-webservers   # Deploy production webservers only
make prod-backends     # Deploy production backends only
make prod-check        # Check production servers (dry-run)
make prod-diff         # Show diff for production servers
make prod-list         # List production inventory
```

### Common Commands

**Test connectivity**:
```bash
# Test staging servers
ansible -i inventories/stg/hosts.ini all -m ping

# Test production servers
ansible -i inventories/prod/hosts.ini all -m ping
```

**Check service status**:
```bash
# Check staging webserver services
ansible -i inventories/stg/hosts.ini webservers -b -m shell -a "systemctl status php8.4-fpm nginx mysql redis-server"

# Check staging backend services
ansible -i inventories/stg/hosts.ini backends -b -m shell -a "systemctl status nginx"
```

**Restart services**:
```bash
# Restart staging nginx
ansible -i inventories/stg/hosts.ini webservers -b -m systemd -a "name=nginx state=restarted"

# Restart staging PHP-FPM
ansible -i inventories/stg/hosts.ini webservers -b -m systemd -a "name=php8.4-fpm state=restarted"
```

**Run ad-hoc commands**:
```bash
# Update packages on staging webservers
ansible -i inventories/stg/hosts.ini webservers -b -m apt -a "update_cache=yes upgrade=dist"
```

## Secure Password Management

This playbook uses **Ansible Vault** to encrypt sensitive data. Each environment has its own encrypted secrets file:

- **Staging secrets**: `inventories/stg/vars/secrets.yml` - Staging MySQL passwords
- **Production secrets**: `inventories/prod/vars/secrets.yml` - Production MySQL passwords (SEPARATE!)
- **Vault password**: `.vault_pass.txt` - Encryption key (never commit, already in .gitignore)

### Managing Secrets

**View decrypted secrets**:
```bash
# Staging
ansible-vault view inventories/stg/vars/secrets.yml

# Production
ansible-vault view inventories/prod/vars/secrets.yml
```

**Edit encrypted secrets**:
```bash
# Staging
ansible-vault edit inventories/stg/vars/secrets.yml

# Production
ansible-vault edit inventories/prod/vars/secrets.yml
```

**Change vault password** (rekey with new password):
```bash
ansible-vault rekey inventories/stg/vars/secrets.yml
```

### Best Practices
- Use different MySQL passwords for staging vs production
- Never commit `.vault_pass.txt` to version control
- Consider using different vault passwords for prod vs staging (advanced)

## Project Structure

Multi-environment role-based architecture following Ansible best practices:

```
.
├── inventories/
│   ├── stg/                          # Staging environment
│   │   ├── hosts.ini                 # Staging hosts
│   │   ├── group_vars/               # Staging group vars
│   │   │   ├── webservers.yml        # Staging webserver config
│   │   │   └── backends.yml          # Staging backend config
│   │   └── vars/
│   │       ├── main.yml              # Staging shared vars
│   │       └── secrets.yml           # Staging secrets (vault)
│   └── prod/                         # Production environment
│       ├── hosts.ini                 # Production hosts
│       ├── group_vars/               # Production group vars
│       │   ├── webservers.yml        # Production webserver config
│       │   └── backends.yml          # Production backend config
│       └── vars/
│           ├── main.yml              # Production shared vars
│           └── secrets.yml           # Production secrets (vault)
├── playbook-stg.yml                  # Staging playbook
├── playbook-prod.yml                 # Production playbook
├── Makefile                          # Convenient deployment commands
└── roles/
    ├── base/                         # Base system packages
    ├── nginx/                        # Nginx + SSL/Certbot
    ├── php/                          # PHP 8.4 + extensions
    ├── mysql/                        # MySQL 8 database
    ├── redis/                        # Redis cache
    ├── xvfb/                         # Virtual framebuffer (backends)
    └── vnc/                          # VNC server (backends)
```

## Configuration Hierarchy

Variables are loaded in the following precedence (highest to lowest):

1. **Host variables**: `inventories/{env}/host_vars/` - Per-host overrides
2. **Group variables**: `inventories/{env}/group_vars/` - Group-specific settings
3. **Environment variables**: `inventories/{env}/vars/` - Environment-wide settings
4. **Role defaults**: `roles/*/defaults/` - Default values

### Environment Differences

**Staging** (`inventories/stg/`):
- Lower resource limits (PHP workers: 50, Redis: 256MB)
- Shorter timeouts (120s)
- Suitable for testing

**Production** (`inventories/prod/`):
- Higher resource limits (PHP workers: 100, Redis: 512MB)
- Longer timeouts (180s)
- Optimized for performance

### Example: Customizing Variables

**Method 1: Environment-wide** (affects all hosts in environment):
```bash
# Edit staging environment vars
vim inventories/stg/vars/main.yml
```

**Method 2: Group-specific** (affects all hosts in group):
```bash
# Edit staging webservers
vim inventories/stg/group_vars/webservers.yml
```

**Method 3: Host-specific** (affects single host):
```ini
# inventories/stg/hosts.ini
[webservers]
web1 ansible_host=web1.example.com nginx_server_name=custom.actlys.com
```

**Method 4: Runtime override** (temporary):
```bash
make stg-deploy --extra-vars "nginx_server_name=custom.actlys.com"
```

### Server Groups

- **webservers**: LEMP stack servers running PHP applications (includes base, php, nginx, mysql, redis roles)
- **backends**: Backend application servers (currently includes base role only, customize as needed)

### Available Roles

Each role is modular and can be applied independently:

- **base**: System packages (curl, wget, vim, htop, atop, git, etc.)
- **nginx**: Nginx web server + SSL certificates with Certbot + auto-renewal cron
  - Automatically uses PHP-FPM config for webservers
  - Automatically uses reverse proxy config for Python backends
- **php**: PHP 8.4 with FPM, OPcache, and extensions
- **mysql**: MySQL 8 database server
- **redis**: Redis in-memory cache

### Nginx Backend Types

The nginx role automatically configures different templates based on `nginx_backend_type`:

**PHP Backend** (`nginx_backend_type: "php"`):
- PHP-FPM integration
- Static file serving
- FastCGI configuration
- Used by webservers group

**Python Backend** (`nginx_backend_type: "python"`):
- Reverse proxy to Python app (default: localhost:8000)
- WebSocket support
- Static/media file serving
- Health check endpoint
- Used by backends group

Configure Python backend settings per environment:
```bash
# Staging
vim inventories/stg/group_vars/backends.yml

# Production
vim inventories/prod/group_vars/backends.yml
```

## What's Installed

### Core Components
- **PHP 8.4** with FPM, OPcache, and extensions (MySQL, Redis, mbstring, XML, cURL, ZIP, GD, Intl)
- **MySQL 8** (MariaDB) with secure root password configuration
- **Nginx** web server with PHP-FPM integration + SSL/TLS certificates via Let's Encrypt Certbot
- **Redis** in-memory cache (256MB, LRU eviction)
- **Base system tools**: ca-certificates, curl, wget, vim, htop, atop, git, unzip, software-properties-common

### Default Configuration

Configuration differs by environment. Customize in `inventories/{env}/group_vars/`:

**Staging PHP-FPM** (`inventories/stg/group_vars/webservers.yml`):
- Max children: 50
- Start servers: 5
- Min spare: 5, Max spare: 10

**Production PHP-FPM** (`inventories/prod/group_vars/webservers.yml`):
- Max children: 100
- Start servers: 10
- Min spare: 10, Max spare: 20

**Staging OPcache**:
- Memory: 128MB
- Max files: 10000

**Production OPcache**:
- Memory: 256MB
- Max files: 20000

**Staging Redis**: 256MB max memory
**Production Redis**: 512MB max memory

**MySQL**:
- Root password: Set from encrypted secrets per environment

## After Installation

**Test your setup**:
```bash
# Check PHP info
curl http://actlys-stg.eastus.cloudapp.azure.com/info.php

# Or visit in browser
http://actlys-stg.eastus.cloudapp.azure.com/info.php
```

**Important paths**:
- Web root: `/var/www/html`
- PHP-FPM socket: `/run/php/php8.4-fpm.sock`
- Nginx config: `/etc/nginx/sites-available/default`
- MySQL credentials: `/root/.my.cnf`

## Configuration Adjustments

### PHP Settings
- Pool settings: `/etc/php/8.4/fpm/pool.d/www.conf`
- OPcache: `/etc/php/8.4/fpm/conf.d/10-opcache.ini`
- PHP.ini: `/etc/php/8.4/fpm/php.ini`

### Web Server
- Nginx config: `/etc/nginx/sites-available/default`
- Reload: `sudo systemctl reload nginx`

### Database
- MySQL config: `/etc/mysql/mysql.conf.d/mysqld.cnf`
- Root credentials: `/root/.my.cnf`

### Cache
- Redis config: `/etc/redis/redis.conf`
- Restart: `sudo systemctl restart redis-server`

## Troubleshooting

**Check service status**:
```bash
sudo systemctl status php8.4-fpm
sudo systemctl status nginx
sudo systemctl status mysql
sudo systemctl status redis-server
```

**View logs**:
```bash
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/php8.4-fpm.log
sudo journalctl -u mysql -f
```

## Security Notes

- MySQL root password is securely encrypted with Ansible Vault
- Redis is bound to localhost only (not exposed externally)
- Nginx denies access to `.ht*` files
- PHP-FPM runs via Unix socket (not TCP)
- Remember to remove `/var/www/html/info.php` in production




sudo systemctl restart php8.4-fpm &&
sudo systemctl restart nginx &&
sudo systemctl restart mysql &&
sudo systemctl restart redis-server
