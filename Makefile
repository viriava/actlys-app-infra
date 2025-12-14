.PHONY: help stg-deploy prod-deploy stg-webservers stg-backends prod-webservers prod-backends stg-list prod-list stg-check stg-diff prod-check prod-diff

help:
	@echo "Available targets:"
	@echo "  stg-deploy        - Deploy all staging servers"
	@echo "  stg-webservers    - Deploy staging webservers only"
	@echo "  stg-backends      - Deploy staging backends only"
	@echo "  stg-check         - Check staging servers (dry-run)"
	@echo "  stg-diff          - Show diff for staging servers"
	@echo "  prod-deploy       - Deploy all production servers"
	@echo "  prod-webservers   - Deploy production webservers only"
	@echo "  prod-backends     - Deploy production backends only"
	@echo "  prod-check        - Check production servers (dry-run)"
	@echo "  prod-diff         - Show diff for production servers"
	@echo "  stg-list          - List staging inventory"
	@echo "  prod-list         - List production inventory"

stg-deploy:
	ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --diff

stg-webservers:
	ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --diff --limit webservers

stg-backends:
	ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --diff --limit backends

prod-deploy:
	ansible-playbook -i inventories/prod/hosts.ini playbook-prod.yml --diff

prod-webservers:
	ansible-playbook -i inventories/prod/hosts.ini playbook-prod.yml --diff --limit webservers

prod-backends:
	ansible-playbook -i inventories/prod/hosts.ini playbook-prod.yml --diff --limit backends

stg-check:
	ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --check

stg-diff:
	ansible-playbook -i inventories/stg/hosts.ini playbook-stg.yml --check --diff

prod-check:
	ansible-playbook -i inventories/prod/hosts.ini playbook-prod.yml --check

prod-diff:
	ansible-playbook -i inventories/prod/hosts.ini playbook-prod.yml --check --diff

stg-list:
	ansible-inventory -i inventories/stg/hosts.ini --list

prod-list:
	ansible-inventory -i inventories/prod/hosts.ini --list
