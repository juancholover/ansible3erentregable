#!/bin/bash
# Script para crear todas las VMs de una vez

echo "=========================================="
echo "  CREACIÓN DE TODAS LAS VMs"
echo "=========================================="
echo ""

export VAULT_TOKEN=root

echo "📦 Creando Windows 11..."
docker exec -e VAULT_TOKEN=$VAULT_TOKEN -w /ansible ansible-control \
  ansible-playbook playbooks/create_win11_simple.yml

echo ""
echo "📦 Creando Ubuntu..."
docker exec -e VAULT_TOKEN=$VAULT_TOKEN -w /ansible ansible-control \
  ansible-playbook playbooks/create_ubuntu_simple.yml

echo ""
echo "📦 Creando pfSense..."
docker exec -e VAULT_TOKEN=$VAULT_TOKEN -w /ansible ansible-control \
  ansible-playbook playbooks/create_pfsense_simple.yml

echo ""
echo "=========================================="
echo "  ✅ TODAS LAS VMs CREADAS"
echo "=========================================="
echo ""
echo "Accede a tu ESXi para verlas:"
echo "  https://168.121.48.254:10104"
echo ""
echo "VMs creadas:"
echo "  1. Windows11-Ansible (3 CPU, 5 GB RAM, 40 GB) - Red: PG-Interno"
echo "  2. Ubuntu-Ansible (2 CPU, 4 GB RAM, 30 GB) - Red: PG-Interno"
echo "  3. pfSense-Ansible (1 CPU, 2 GB RAM, 20 GB) - WAN: Lab-Academico, LAN: PG-Interno"
echo ""
echo "Las ISOs están montadas y listas para instalar."
echo "=========================================="
