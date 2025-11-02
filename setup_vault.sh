#!/bin/bash
# Script para crear archivo de credenciales cifrado con Ansible Vault

echo "=========================================="
echo "Configuración de Ansible Vault"
echo "=========================================="
echo ""
echo "Este script te ayudará a crear un archivo de credenciales cifrado."
echo ""

read -p "Introduce la IP de tu vCenter/ESXi: " vcenter_ip
read -p "Introduce tu usuario de vCenter/ESXi: " vcenter_user
read -sp "Introduce tu contraseña de vCenter/ESXi: " vcenter_pass
echo ""

# Crear archivo temporal con las credenciales
cat > /tmp/vault_temp.yml <<EOF
---
# Credenciales cifradas de vCenter/ESXi
vault_vcenter_hostname: "${vcenter_ip}"
vault_vcenter_username: "${vcenter_user}"
vault_vcenter_password: "${vcenter_pass}"
EOF

# Cifrar el archivo
echo ""
echo "Ahora introduce una contraseña para cifrar este archivo (recuérdala):"
ansible-vault encrypt /tmp/vault_temp.yml --output group_vars/vault.yml

# Limpiar archivo temporal
rm -f /tmp/vault_temp.yml

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Archivo de credenciales cifrado creado: group_vars/vault.yml"
    echo ""
    echo "Ahora edita group_vars/all.yml y cambia estas líneas:"
    echo ""
    echo "vcenter_hostname: \"{{ vault_vcenter_hostname }}\""
    echo "vcenter_username: \"{{ vault_vcenter_username }}\""
    echo "vcenter_password: \"{{ vault_vcenter_password }}\""
    echo ""
    echo "Para ejecutar playbooks usa:"
    echo "ansible-playbook playbooks/create_all_vms.yml --ask-vault-pass"
else
    echo ""
    echo "❌ Error al crear el archivo cifrado"
fi
