# LEMP Stack Ansible Playbook

Automated deployment of a complete LEMP (Linux, Nginx, MySQL, PHP) stack with Redis on Debian-based systems.

## Requirements
- Debian 11/12/13 or Ubuntu 20.04+
- Ansible 2.9+
- SSH access to target server

## Quick Start

### One-Time Setup

1. **Install required Ansible collections**:
   ```bash
   ansible-galaxy collection install -r requirements.yml
   ```

2. **Configure your server inventory** - Edit [inventory.ini](inventory.ini):
   ```ini
   [webservers]
   your_server ansible_host=your-server.com ansible_user=your_user
   ```

3. **Set vault password** - Edit [.vault_pass.txt](.vault_pass.txt) with a strong password

4. **Configure secrets** - Set your MySQL root password:
   ```bash
   ansible-vault edit vars/secrets.yml --vault-password-file .vault_pass.txt
   ```
   Update `mysql_root_password` to your desired secure password

5. **Customize configuration** (optional):
   - Edit [vars/main.yml](vars/main.yml) for global settings (PHP-FPM, OPcache, Redis, etc.)
   - Edit [group_vars/webservers.yml](group_vars/webservers.yml) for webserver-specific settings
   - Edit [group_vars/backends.yml](group_vars/backends.yml) for backend-specific settings
   - Set host-specific variables directly in [inventory.ini](inventory.ini)

### Deploy

**Run the playbook for all hosts**:
```bash
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt
```

**Run the playbook for a specific group**:
```bash
# Run only for webservers
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --limit webservers

# Run only for backends
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --limit backends

# Run for specific host
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --limit actlys_stg
```

**Run specific roles only**:
```bash
# Run only the base role for all servers
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --tags base

# Run only nginx role for webservers
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --limit webservers --tags nginx

# Run multiple roles
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --tags "php,mysql"
```

**Check deployment** (dry-run):
```bash
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --check
```

**Run with verbose output**:
```bash
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt -v
```

### Common Commands

**Test connectivity**:
```bash
# Test all servers
ansible -i inventory.ini all -m ping

# Test webservers only
ansible -i inventory.ini webservers -m ping

# Test backends only
ansible -i inventory.ini backends -m ping
```

**Check service status**:
```bash
# Check webserver services
ansible -i inventory.ini webservers -b -m shell -a "systemctl status php8.4-fpm nginx mysql redis-server"

# Check backend services
ansible -i inventory.ini backends -b -m shell -a "systemctl status nginx"
```

**Restart services**:
```bash
# Restart services on webservers
ansible -i inventory.ini webservers -b -m systemd -a "name=nginx state=restarted"
ansible -i inventory.ini webservers -b -m systemd -a "name=php8.4-fpm state=restarted"

# Restart services on backends
ansible -i inventory.ini backends -b -m systemd -a "name=nginx state=restarted"
```

**Run ad-hoc commands on specific groups**:
```bash
# Update packages on webservers only
ansible -i inventory.ini webservers -b -m apt -a "update_cache=yes upgrade=dist"

# Update packages on backends only
ansible -i inventory.ini backends -b -m apt -a "update_cache=yes upgrade=dist"
```

## Secure Password Management

This playbook uses **Ansible Vault** to encrypt sensitive data:

- **Encrypted file**: [vars/secrets.yml](vars/secrets.yml) - Contains MySQL root password (safe to commit)
- **Vault password**: [.vault_pass.txt](.vault_pass.txt) - Encryption key (never commit, already in .gitignore)

### Managing Secrets

**View decrypted secrets** (display contents without modifying file):
```bash
ansible-vault view vars/secrets.yml --vault-password-file .vault_pass.txt
```

**Edit encrypted secrets** (edit in-place, remains encrypted):
```bash
ansible-vault edit vars/secrets.yml --vault-password-file .vault_pass.txt
```

**Change vault password** (rekey with new password):
```bash
ansible-vault rekey vars/secrets.yml --vault-password-file .vault_pass.txt
```

**Decrypt file temporarily** (not recommended for production):
```bash
ansible-vault decrypt vars/secrets.yml --vault-password-file .vault_pass.txt
```

**Re-encrypt file**:
```bash
ansible-vault encrypt vars/secrets.yml --vault-password-file .vault_pass.txt
```

**Interactive mode** (prompts for password instead of using file):
```bash
ansible-vault view vars/secrets.yml
ansible-vault edit vars/secrets.yml
```

## Project Structure

This playbook uses a role-based architecture for better modularity and flexibility:

```
.
├── inventory.ini           # Server inventory (webservers, backends)
├── playbook.yml           # Main playbook orchestrating roles
├── vars/
│   ├── main.yml          # Global configuration variables
│   └── secrets.yml       # Encrypted secrets (Ansible Vault)
├── group_vars/
│   ├── webservers.yml    # Webserver group-specific variables
│   └── backends.yml      # Backend group-specific variables
├── roles/
│   ├── base/             # Base system packages
│   ├── nginx/            # Nginx + SSL/Certbot
│   ├── php/              # PHP 8.4 + extensions
│   ├── mysql/            # MySQL 8 database
│   └── redis/            # Redis cache
└── templates/            # Legacy templates (moved to roles)
```

## Configuration Hierarchy

Variables are loaded in the following order (later overrides earlier):

1. **Global defaults**: [vars/main.yml](vars/main.yml) - Settings for all servers
2. **Group variables**: [group_vars/](group_vars/) - Group-specific overrides
   - [group_vars/webservers.yml](group_vars/webservers.yml) - Only for webservers
   - [group_vars/backends.yml](group_vars/backends.yml) - Only for backends
3. **Host variables**: [inventory.ini](inventory.ini) - Per-host overrides (highest priority)

### Example: Setting Different Server Names

**Method 1: Group variables** (recommended for group-wide settings):
```yaml
# group_vars/backends.yml
nginx_server_name: "api-backend.actlys.com"
```

**Method 2: Host variables** (for per-host customization):
```ini
# inventory.ini
[backends]
backend1 ansible_host=backend1.example.com nginx_server_name=api1.actlys.com
backend2 ansible_host=backend2.example.com nginx_server_name=api2.actlys.com
```

**Method 3: Playbook variables** (for temporary overrides):
```bash
ansible-playbook -i inventory.ini playbook.yml --extra-vars "nginx_server_name=custom.actlys.com"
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

Configure Python backend settings in [group_vars/backends.yml](group_vars/backends.yml):
```yaml
python_app_host: "127.0.0.1"
python_app_port: "8000"
python_static_root: "/var/www/api/static/"
python_media_root: "/var/www/api/media/"
```

## What's Installed

### Core Components
- **PHP 8.4** with FPM, OPcache, and extensions (MySQL, Redis, mbstring, XML, cURL, ZIP, GD, Intl)
- **MySQL 8** (MariaDB) with secure root password configuration
- **Nginx** web server with PHP-FPM integration + SSL/TLS certificates via Let's Encrypt Certbot
- **Redis** in-memory cache (256MB, LRU eviction)
- **Base system tools**: ca-certificates, curl, wget, vim, htop, atop, git, unzip, software-properties-common

### Default Configuration

All configuration can be customized in [vars/main.yml](vars/main.yml):

**PHP-FPM Pool**:
- Max children: 50
- Start servers: 5
- Min spare: 5, Max spare: 10
- Socket: `/run/php/php8.4-fpm.sock`

**OPcache**:
- Memory: 128MB
- Max files: 10000
- Revalidate frequency: 2 seconds

**Redis**:
- Bind: 127.0.0.1 (localhost only)
- Max memory: 256MB
- Eviction policy: allkeys-lru

**MySQL**:
- Root password: Set from encrypted [vars/secrets.yml](vars/secrets.yml)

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
