#!/bin/bash
# Script para inicializar y configurar Vault con credenciales de ESXi

set -e

echo "=========================================="
echo "  Inicializando HashiCorp Vault"
echo "=========================================="
echo ""

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configuración
VAULT_ADDR="http://localhost:8200"
VAULT_TOKEN="root"  # Token de desarrollo
VAULT_NAMESPACE="vault"
POD_NAME=$(kubectl get pod -n ${VAULT_NAMESPACE} -l app=vault -o jsonpath="{.items[0].metadata.name}")

echo -e "${YELLOW}Pod de Vault: ${POD_NAME}${NC}"
echo ""

# Forward del puerto para acceder a Vault
echo -e "${YELLOW}[1/6] Configurando port-forward...${NC}"
kubectl port-forward -n ${VAULT_NAMESPACE} ${POD_NAME} 8200:8200 &
PF_PID=$!
sleep 3

# Función para limpiar al salir
cleanup() {
    echo ""
    echo -e "${YELLOW}Limpiando port-forward...${NC}"
    kill $PF_PID 2>/dev/null || true
}
trap cleanup EXIT

# Exportar variables
export VAULT_ADDR=${VAULT_ADDR}
export VAULT_TOKEN=${VAULT_TOKEN}

echo -e "${YELLOW}[2/6] Verificando estado de Vault...${NC}"
vault status || true

echo ""
echo -e "${YELLOW}[3/6] Habilitando KV secrets engine v2...${NC}"
vault secrets enable -path=secret kv-v2 2>/dev/null || echo "Ya existe"

echo ""
echo -e "${YELLOW}[4/6] Creando política para Ansible...${NC}"
cat > /tmp/ansible-policy.hcl <<EOF
# Política para que Ansible lea secretos de VMware
path "secret/data/vmware/*" {
  capabilities = ["read", "list"]
}

path "secret/metadata/vmware/*" {
  capabilities = ["list"]
}
EOF

vault policy write ansible-policy /tmp/ansible-policy.hcl
rm /tmp/ansible-policy.hcl

echo ""
echo -e "${YELLOW}[5/6] Almacenando credenciales de ESXi FIA-LCISA4...${NC}"

# Credenciales de ESXi
ESXI_HOST="172.17.25.04"
ESXI_USER="root"
ESXI_PASSWORD="qwe123\$"

vault kv put secret/vmware/esxi \
  hostname="${ESXI_HOST}" \
  username="${ESXI_USER}" \
  password="${ESXI_PASSWORD}" \
  description="Credenciales ESXi FIA-LCISA4"

echo -e "${GREEN}✅ Credenciales almacenadas${NC}"

echo ""
echo -e "${YELLOW}[6/6] Verificando credenciales almacenadas...${NC}"
vault kv get secret/vmware/esxi

echo ""
echo -e "${YELLOW}Habilitando autenticación Kubernetes...${NC}"
vault auth enable kubernetes 2>/dev/null || echo "Ya existe"

# Configurar Kubernetes auth
kubectl exec -n ${VAULT_NAMESPACE} ${POD_NAME} -- sh -c '
  KUBERNETES_HOST="https://kubernetes.default.svc:443"
  SA_JWT_TOKEN=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
  SA_CA_CERT=$(cat /var/run/secrets/kubernetes.io/serviceaccount/ca.crt)
  
  vault write auth/kubernetes/config \
    kubernetes_host="${KUBERNETES_HOST}" \
    kubernetes_ca_cert="${SA_CA_CERT}" \
    disable_local_ca_jwt="true"
' 2>/dev/null || true

echo ""
echo -e "${YELLOW}Creando rol para Ansible en Kubernetes...${NC}"
vault write auth/kubernetes/role/ansible \
  bound_service_account_names=ansible-vault-sa \
  bound_service_account_namespaces=default \
  policies=ansible-policy \
  ttl=1h

echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Vault inicializado correctamente"
echo "==========================================${NC}"
echo ""
echo "Información importante:"
echo "  Vault Address: ${VAULT_ADDR}"
echo "  Root Token: ${VAULT_TOKEN}"
echo "  ESXi Host: ${ESXI_HOST}"
echo ""
echo -e "${YELLOW}Credenciales almacenadas en:${NC}"
echo "  secret/vmware/esxi"
echo ""
echo -e "${YELLOW}Para acceder desde Ansible:${NC}"
echo '  {{ lookup("community.hashi_vault.vault_kv2_get", "secret/vmware/esxi") }}'
echo ""
echo -e "${RED}⚠️  IMPORTANTE EN PRODUCCIÓN:${NC}"
echo "  1. Cambiar el token root"
echo "  2. Habilitar TLS"
echo "  3. Usar backend de almacenamiento distribuido (Consul, etcd)"
echo "  4. Configurar unsealing automático"
echo ""
