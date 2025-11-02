#!/bin/bash
# Script de inicio rápido - Despliegue completo con Vault

set -e

echo "=========================================="
echo "  Setup Completo - Ansible + Vault + K8s"
echo "  ESXi FIA-LCISA4: 172.17.25.04"
echo "=========================================="
echo ""

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Función para verificar comando
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# 1. Verificar requisitos
echo -e "${YELLOW}[1/7] Verificando requisitos...${NC}"

if ! command_exists kubectl; then
    echo -e "${RED}❌ kubectl no está instalado${NC}"
    exit 1
fi
echo -e "${GREEN}✅ kubectl${NC}"

if ! command_exists ansible; then
    echo -e "${YELLOW}⚠️  Ansible no está instalado, instalando...${NC}"
    pip install ansible
fi
echo -e "${GREEN}✅ ansible${NC}"

if ! command_exists vault; then
    echo -e "${YELLOW}⚠️  Vault CLI no está instalado${NC}"
    echo "Puedes instalarlo con: brew install vault (Mac) o snap install vault (Linux)"
    read -p "¿Continuar sin Vault CLI? (s/n): " continue_without_vault
    if [[ ! $continue_without_vault =~ ^[sS]$ ]]; then
        exit 1
    fi
fi

# 2. Instalar dependencias
echo ""
echo -e "${YELLOW}[2/7] Instalando dependencias de Python...${NC}"
pip install -r requirements.txt -q

# 3. Instalar colecciones de Ansible
echo ""
echo -e "${YELLOW}[3/7] Instalando colecciones de Ansible...${NC}"
ansible-galaxy collection install community.vmware community.hashi_vault

# 4. Verificar cluster de Kubernetes
echo ""
echo -e "${YELLOW}[4/7] Verificando cluster de Kubernetes...${NC}"
if ! kubectl cluster-info &>/dev/null; then
    echo -e "${RED}❌ No se puede conectar al cluster de Kubernetes${NC}"
    echo "Asegúrate de tener un cluster activo y kubeconfig configurado"
    exit 1
fi
echo -e "${GREEN}✅ Cluster de Kubernetes accesible${NC}"

# 5. Desplegar Vault
echo ""
echo -e "${YELLOW}[5/7] Desplegando HashiCorp Vault en Kubernetes...${NC}"
./kubernetes/deploy-vault.sh

# 6. Inicializar Vault
echo ""
echo -e "${YELLOW}[6/7] Inicializando Vault con credenciales de ESXi...${NC}"
sleep 5
./vault/init-vault.sh

# 7. Verificar todo
echo ""
echo -e "${YELLOW}[7/7] Verificando configuración...${NC}"

# Port forward para testing
kubectl port-forward -n vault svc/vault 8200:8200 &
PF_PID=$!
sleep 3

export VAULT_ADDR="http://localhost:8200"
export VAULT_TOKEN="root"

if command_exists vault; then
    echo ""
    echo "Verificando credenciales en Vault:"
    vault kv get secret/vmware/esxi || true
fi

# Limpiar
kill $PF_PID 2>/dev/null || true

echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Setup completado exitosamente"
echo "==========================================${NC}"
echo ""
echo -e "${YELLOW}Información de despliegue:${NC}"
echo "  ESXi Host: 172.17.25.04"
echo "  Vault URL (interno): http://vault.vault.svc.cluster.local:8200"
echo "  Vault URL (externo): http://<NODE_IP>:30200"
echo "  Vault Token: root"
echo ""
echo -e "${YELLOW}Próximos pasos:${NC}"
echo ""
echo "1. Verificar que las ISOs estén en el datastore:"
echo "   - Win11_25H2_Spanish_x64.iso"
echo "   - ubuntu-24.04.3-desktop-amd64.iso"
echo "   - pfSense-CE-2.7.2-RELEASE-amd64.iso"
echo ""
echo "2. Ajustar configuración en group_vars/all_vault.yml si es necesario:"
echo "   ${YELLOW}nano group_vars/all_vault.yml${NC}"
echo ""
echo "3. Crear todas las VMs:"
echo "   ${YELLOW}export VAULT_ADDR=http://localhost:8200${NC}"
echo "   ${YELLOW}export VAULT_TOKEN=root${NC}"
echo "   ${YELLOW}kubectl port-forward -n vault svc/vault 8200:8200 &${NC}"
echo "   ${YELLOW}ansible-playbook playbooks/create_all_vms_vault.yml${NC}"
echo ""
echo "4. O crear VMs individuales:"
echo "   ${YELLOW}ansible-playbook playbooks/create_windows11.yml${NC}"
echo "   ${YELLOW}ansible-playbook playbooks/create_ubuntu.yml${NC}"
echo "   ${YELLOW}ansible-playbook playbooks/create_pfsense.yml${NC}"
echo ""
echo "Para más información:"
echo "  ${YELLOW}cat VAULT_GUIDE.md${NC}"
echo "  ${YELLOW}cat README.md${NC}"
echo ""
