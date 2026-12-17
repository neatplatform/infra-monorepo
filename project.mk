## Common rules for managing a Terraform project.
##

.DEFAULT_GOAL := help
SHELL         := /bin/bash


#### Terraform

terraform.tfvars: ## Create an empty variables file
	@ touch terraform.tfvars;

remote.tfbackend: ## Create an empty remote backend config
	@ echo 'token = ""' > remote.tfbackend;

.PHONY: init
init: ## Initialize Terraform with the remote backend config
	terraform init -backend-config=remote.tfbackend

.PHONY: clean
clean: ## Remove local Terraform state and cached providers
	@ rm -rf .terraform terraform.tfstate terraform.tfstate.backup


#### Help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN { FS = ":.*## " } \
		/^####/ { printf "\n\033[1m%s\033[0m\n\n", substr($$0, 6) } \
		/^[a-zA-Z0-9._-]+:.*## / { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo
