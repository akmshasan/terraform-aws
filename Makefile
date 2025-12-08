.PHONY: dev prod qa landing-zone dev-init dev-plan dev-apply dev-destroy dev-destroy-module prod-init prod-plan prod-apply prod-destroy prod-destroy-module qa-init qa-plan qa-apply qa-destroy qa-destroy-module landing-zone-init landing-zone-plan landing-zone-apply landing-zone-destroy landing-zone-destroy-module fmt validate dev-fmt dev-validate prod-fmt prod-validate qa-fmt qa-validate landing-zone-fmt landing-zone-validate dev-list prod-list qa-list landing-zone-list list-all check-costs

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

landing-zone:
	@echo "Running landing-zone environment..."
	@cd landing-zone && \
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

landing-zone-init:
	@echo "Initializing landing-zone environment..."
	@cd landing-zone && terraform init

landing-zone-plan:
	@echo "Planning landing-zone environment..."
	@cd landing-zone && terraform plan

landing-zone-apply:
	@echo "Applying landing-zone environment..."
	@cd landing-zone && terraform apply -auto-approve

dev-destroy:
	@echo "Destroying dev environment..."
	@cd dev && terraform destroy -auto-approve

prod-destroy:
	@echo "Destroying prod environment..."
	@cd prod && terraform destroy -auto-approve

qa-destroy:
	@echo "Destroying qa environment..."
	@cd qa && terraform destroy -auto-approve

landing-zone-destroy:
	@echo "Destroying landing-zone environment..."
	@cd landing-zone && terraform destroy -auto-approve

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

landing-zone-destroy-module:
	@if [ -z "$(MODULE)" ]; then \
		echo "Error: MODULE parameter is required. Usage: make landing-zone-destroy-module MODULE=organization"; \
		exit 1; \
	fi
	@echo "Destroying module $(MODULE) in landing-zone environment..."
	@cd landing-zone && terraform destroy -target=module.$(MODULE) -auto-approve

fmt:
	@echo "Formatting all environments..."
	@terraform fmt -recursive

validate: dev-validate prod-validate qa-validate landing-zone-validate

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

landing-zone-fmt:
	@echo "Formatting landing-zone environment..."
	@cd landing-zone && terraform fmt

landing-zone-validate:
	@echo "Validating landing-zone environment..."
	@cd landing-zone && terraform validate

# List resources in each environment
dev-list:
	@echo "=== Dev Environment Resources ==="
	@cd dev && terraform state list

prod-list:
	@echo "=== Prod Environment Resources ==="
	@cd prod && terraform state list

qa-list:
	@echo "=== QA Environment Resources ==="
	@cd qa && terraform state list

landing-zone-list:
	@echo "=== Landing Zone Resources ==="
	@cd landing-zone && terraform state list

# List all resources across all environments
list-all:
	@echo "=== Dev Environment ==="
	@cd dev && terraform state list | wc -l | xargs -I {} echo "Resources: {}"
	@echo ""
	@echo "=== Prod Environment ==="
	@cd prod && terraform state list | wc -l | xargs -I {} echo "Resources: {}"
	@echo ""
	@echo "=== QA Environment ==="
	@cd qa && terraform state list | wc -l | xargs -I {} echo "Resources: {}"
	@echo ""
	@echo "=== Landing Zone ==="
	@cd landing-zone && terraform state list | wc -l | xargs -I {} echo "Resources: {}"

# Check expensive resources that incur costs
check-costs:
	@echo "=== Checking Expensive Resources ==="
	@echo ""
	@echo "NAT Gateways ($$32-45/month each):"
	@aws ec2 describe-nat-gateways --filter "Name=state,Values=available" \
		--query 'NatGateways[*].[NatGatewayId,SubnetId,Tags[?Key==`Name`].Value|[0]]' \
		--output table 2>/dev/null || echo "  Error: Unable to query (check AWS credentials)"
	@echo ""
	@echo "Transit Gateways ($$36/month each):"
	@aws ec2 describe-transit-gateways --filter "Name=state,Values=available" \
		--query 'TransitGateways[*].[TransitGatewayId,State,Tags[?Key==`Name`].Value|[0]]' \
		--output table 2>/dev/null || echo "  Error: Unable to query (check AWS credentials)"
	@echo ""
	@echo "Running EC2 Instances:"
	@aws ec2 describe-instances --filters "Name=instance-state-name,Values=running" \
		--query 'Reservations[*].Instances[*].[InstanceId,InstanceType,Tags[?Key==`Name`].Value|[0],LaunchTime]' \
		--output table 2>/dev/null || echo "  Error: Unable to query (check AWS credentials)"
	@echo ""
	@echo "Load Balancers:"
	@aws elbv2 describe-load-balancers \
		--query 'LoadBalancers[*].[LoadBalancerName,Type,State.Code]' \
		--output table 2>/dev/null || echo "  Error: Unable to query (check AWS credentials)"
