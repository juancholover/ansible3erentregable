#!/bin/bash
# Script para desplegar HashiCorp Vault en Kubernetes

set -e

echo "=========================================="
echo "  Desplegando HashiCorp Vault en K8s"
echo "=========================================="
echo ""

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Verificar kubectl
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl no está instalado${NC}"
    exit 1
fi

echo -e "${YELLOW}[1/5] Creando namespace vault...${NC}"
kubectl apply -f kubernetes/vault-namespace.yaml
sleep 2

echo -e "${YELLOW}[2/5] Configurando RBAC...${NC}"
kubectl apply -f kubernetes/vault-rbac.yaml
sleep 2

echo -e "${YELLOW}[3/5] Desplegando Vault...${NC}"
kubectl apply -f kubernetes/vault-deployment.yaml

echo -e "${YELLOW}[4/5] Esperando a que Vault esté listo...${NC}"
kubectl wait --for=condition=ready pod -l app=vault -n vault --timeout=120s

echo -e "${YELLOW}[5/5] Verificando estado...${NC}"
kubectl get pods -n vault
kubectl get svc -n vault

echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Vault desplegado exitosamente"
echo "==========================================${NC}"
echo ""
echo "Información de acceso:"
echo "  Namespace: vault"
echo "  Service interno: vault.vault.svc.cluster.local:8200"
echo "  NodePort (externo): <NODE_IP>:30200"
echo ""
echo -e "${YELLOW}IMPORTANTE:${NC}"
echo "  Token de desarrollo: root"
echo "  ⚠️  Cambiar en producción"
echo ""
echo "Próximo paso:"
echo "  ./vault/init-vault.sh"
echo ""
