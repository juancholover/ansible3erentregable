---
# Makefile helper - Atajos para comandos comunes

.PHONY: help install check create-all create-windows create-ubuntu create-pfsense start stop restart delete clean

help:
	@echo "Comandos disponibles:"
	@echo "  make install        - Instalar dependencias"
	@echo "  make check          - Verificar sintaxis de playbooks"
	@echo "  make create-all     - Crear todas las VMs"
	@echo "  make create-windows - Crear VM Windows 11"
	@echo "  make create-ubuntu  - Crear VM Ubuntu"
	@echo "  make create-pfsense - Crear VM pfSense"
	@echo "  make start          - Encender todas las VMs"
	@echo "  make stop           - Apagar todas las VMs"
	@echo "  make restart        - Reiniciar todas las VMs"
	@echo "  make delete         - Eliminar todas las VMs"
	@echo "  make clean          - Limpiar logs y cache"

install:
	pip install -r requirements.txt
	ansible-galaxy collection install community.vmware

check:
	ansible-playbook playbooks/create_all_vms.yml --syntax-check
	ansible-inventory --graph

create-all:
	ansible-playbook playbooks/create_all_vms.yml

create-windows:
	ansible-playbook playbooks/create_windows11.yml

create-ubuntu:
	ansible-playbook playbooks/create_ubuntu.yml

create-pfsense:
	ansible-playbook playbooks/create_pfsense.yml

start:
	ansible-playbook playbooks/manage_vm_state.yml -e "vm_desired_state=poweredon"

stop:
	ansible-playbook playbooks/manage_vm_state.yml -e "vm_desired_state=poweredoff"

restart:
	ansible-playbook playbooks/manage_vm_state.yml -e "vm_desired_state=restarted"

delete:
	ansible-playbook playbooks/delete_vms.yml

clean:
	rm -f ansible.log
	rm -rf /tmp/ansible_fact_cache/
	find . -type f -name "*.retry" -delete
