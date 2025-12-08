.PHONY: dev prod qa dev-init dev-plan dev-apply dev-destroy dev-destroy-module prod-init prod-plan prod-apply prod-destroy prod-destroy-module qa-init qa-plan qa-apply qa-destroy qa-destroy-module fmt validate dev-fmt dev-validate prod-fmt prod-validate qa-fmt qa-validate

dev:
	@echo "Running dev environment..."
	@cd dev && \
		terraform init && \
		terraform fmt && \
		terraform validate && \
		terraform plan -detailed-exitcode -out=tfplan || \
		(if [ $$? -eq 2 ]; then terraform apply tfplan && rm tfplan; else rm -f tfplan; fi)

prod:
	@echo "Running prod environment..."
	@cd prod && \
		terraform init && \
		terraform fmt && \
		terraform validate && \
		terraform plan -detailed-exitcode -out=tfplan || \
		(if [ $$? -eq 2 ]; then terraform apply tfplan && rm tfplan; else rm -f tfplan; fi)

qa:
	@echo "Running qa environment..."
	@cd qa && \
		terraform init && \
		terraform fmt && \
		terraform validate && \
		terraform plan -detailed-exitcode -out=tfplan || \
		(if [ $$? -eq 2 ]; then terraform apply tfplan && rm tfplan; else rm -f tfplan; fi)

dev-init:
	@echo "Initializing dev environment..."
	@cd dev && terraform init

dev-plan:
	@echo "Planning dev environment..."
	@cd dev && terraform plan

dev-apply:
	@echo "Applying dev environment..."
	@cd dev && terraform apply -auto-approve

prod-init:
	@echo "Initializing prod environment..."
	@cd prod && terraform init

prod-plan:
	@echo "Planning prod environment..."
	@cd prod && terraform plan

prod-apply:
	@echo "Applying prod environment..."
	@cd prod && terraform apply -auto-approve

qa-init:
	@echo "Initializing qa environment..."
	@cd qa && terraform init

qa-plan:
	@echo "Planning qa environment..."
	@cd qa && terraform plan

qa-apply:
	@echo "Applying qa environment..."
	@cd qa && terraform apply -auto-approve

dev-destroy:
	@echo "Destroying dev environment..."
	@cd dev && terraform destroy -auto-approve

prod-destroy:
	@echo "Destroying prod environment..."
	@cd prod && terraform destroy -auto-approve

qa-destroy:
	@echo "Destroying qa environment..."
	@cd qa && terraform destroy -auto-approve

# Destroy specific module in an environment
# Usage: make dev-destroy-module MODULE=vpc
dev-destroy-module:
	@if [ -z "$(MODULE)" ]; then \
		echo "Error: MODULE parameter is required. Usage: make dev-destroy-module MODULE=vpc"; \
		exit 1; \
	fi
	@echo "Destroying module $(MODULE) in dev environment..."
	@cd dev && terraform destroy -target=module.$(MODULE) -auto-approve

prod-destroy-module:
	@if [ -z "$(MODULE)" ]; then \
		echo "Error: MODULE parameter is required. Usage: make prod-destroy-module MODULE=vpc"; \
		exit 1; \
	fi
	@echo "Destroying module $(MODULE) in prod environment..."
	@cd prod && terraform destroy -target=module.$(MODULE) -auto-approve

qa-destroy-module:
	@if [ -z "$(MODULE)" ]; then \
		echo "Error: MODULE parameter is required. Usage: make qa-destroy-module MODULE=vpc"; \
		exit 1; \
	fi
	@echo "Destroying module $(MODULE) in qa environment..."
	@cd qa && terraform destroy -target=module.$(MODULE) -auto-approve

fmt:
	@echo "Formatting all environments..."
	@terraform fmt -recursive

validate: dev-validate prod-validate qa-validate

dev-fmt:
	@echo "Formatting dev environment..."
	@cd dev && terraform fmt

dev-validate:
	@echo "Validating dev environment..."
	@cd dev && terraform validate

prod-fmt:
	@echo "Formatting prod environment..."
	@cd prod && terraform fmt

prod-validate:
	@echo "Validating prod environment..."
	@cd prod && terraform validate

qa-fmt:
	@echo "Formatting qa environment..."
	@cd qa && terraform fmt

qa-validate:
	@echo "Validating qa environment..."
	@cd qa && terraform validate
