include ../../project.mk


# Hooks into the shared targets.

terraform.tfvars: github-tfvars

.PHONY: github-tfvars
github-tfvars:
	@ echo 'github_token = ""' > terraform.tfvars;
