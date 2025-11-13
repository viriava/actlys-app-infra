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

5. **Customize configuration** (optional) - Edit [vars/main.yml](vars/main.yml) to adjust:
   - PHP-FPM pool settings
   - OPcache configuration
   - Redis memory limits
   - Web root directory

### Deploy

**Run the playbook**:
```bash
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt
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
ansible -i inventory.ini webservers -m ping
```

**Check service status**:
```bash
ansible -i inventory.ini webservers -b -m shell -a "systemctl status php8.4-fpm nginx mysql redis-server"
```

**Restart services**:
```bash
ansible -i inventory.ini webservers -b -m systemd -a "name=nginx state=restarted"
ansible -i inventory.ini webservers -b -m systemd -a "name=php8.4-fpm state=restarted"
```

**Update configuration and reload**:
```bash
# Edit vars/main.yml with your changes, then:
ansible-playbook -i inventory.ini playbook.yml --vault-password-file .vault_pass.txt --tags config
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

## What's Installed

### Core Components
- **PHP 8.4** with FPM, OPcache, and extensions (MySQL, Redis, mbstring, XML, cURL, ZIP, GD, Intl)
- **MySQL 8** (MariaDB) with secure root password configuration
- **Nginx** web server with PHP-FPM integration
- **Redis** in-memory cache (256MB, LRU eviction)
- **System tools**: vim, htop, atop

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
