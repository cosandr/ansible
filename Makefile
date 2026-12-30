PYTHON_VERSION := 3.14.6
VENV_NAME := $(strip $(shell cat .python-version))
PYENV_DIR := $(HOME)/.pyenv

.PHONY: git-hooks inventory venv

git-hooks:
	./git-init.sh

inventory:
	./playbooks/generate_inventory.yml -t network -D
	./playbooks/generate_inventory.yml -t hosts -D

venv:
	@test -d $(PYENV_DIR)/versions/$(PYTHON_VERSION) || pyenv install $(PYTHON_VERSION)
	@if [ -x $(PYENV_DIR)/versions/$(VENV_NAME)/bin/python ] && \
		[ "$$($(PYENV_DIR)/versions/$(VENV_NAME)/bin/python -V 2>&1 | cut -d' ' -f2)" != "$(PYTHON_VERSION)" ]; then \
		echo "Python version changed, recreating $(VENV_NAME)"; \
		pyenv virtualenv-delete -f $(VENV_NAME); \
		fi
	@test -d $(PYENV_DIR)/versions/$(VENV_NAME) || pyenv virtualenv $(PYTHON_VERSION) $(VENV_NAME)
	$(PYENV_DIR)/versions/$(VENV_NAME)/bin/pip install -U pip wheel setuptools
	$(PYENV_DIR)/versions/$(VENV_NAME)/bin/pip install -U -r requirements-venv.txt
	$(PYENV_DIR)/versions/$(VENV_NAME)/bin/pip install -U -r requirements.txt
