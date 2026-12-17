## Common rules for managing a Terraform module.
##

.DEFAULT_GOAL := help
SHELL         := /bin/bash


#### Documentation

.PHONY: docs
docs: ## Generate README.md from the Terraform code
	terraform-docs markdown table . > README.md


#### Help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN { FS = ":.*## " } \
		/^####/ { printf "\n\033[1m%s\033[0m\n\n", substr($$0, 6) } \
		/^[a-zA-Z0-9._-]+:.*## / { printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo
