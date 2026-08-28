.PHONY: fmt validate render test

fmt:
	terraform -chdir=terraform fmt -recursive

validate:
	terraform -chdir=terraform init -backend=false
	terraform -chdir=terraform validate

render:
	kubectl kustomize kubernetes/overlays/primary >/dev/null
	kubectl kustomize kubernetes/overlays/secondary >/dev/null

test:
	python3 -m compileall -q apps/common
	python3 -m json.tool observability/grafana/dashboard.json >/dev/null
	bash -n scripts/*.sh
