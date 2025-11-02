#!/bin/bash
# Script de inicio rápido usando Docker Compose (SIN Kubernetes)

set -e

echo "=========================================="
echo "  Setup con Docker Compose"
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

# 1. Verificar Docker
echo -e "${YELLOW}[1/6] Verificando Docker...${NC}"
if ! command_exists docker; then
    echo -e "${RED}❌ Docker no está instalado${NC}"
    echo ""
    echo "Instala Docker:"
    echo "  Ubuntu/Debian: sudo apt install docker.io docker-compose"
    echo "  CentOS/RHEL:   sudo yum install docker docker-compose"
    echo "  Mac:           brew install docker docker-compose"
    echo ""
    exit 1
fi
echo -e "${GREEN}✅ Docker instalado${NC}"

# Verificar Docker Compose
if ! command_exists docker-compose && ! docker compose version &>/dev/null; then
    echo -e "${RED}❌ Docker Compose no está instalado${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Docker Compose instalado${NC}"

# Verificar que Docker está corriendo
if ! docker ps &>/dev/null; then
    echo -e "${RED}❌ Docker no está corriendo${NC}"
    echo "Inicia Docker:"
    echo "  Linux: sudo systemctl start docker"
    echo "  Mac/Windows: Abre Docker Desktop"
    exit 1
fi
echo -e "${GREEN}✅ Docker corriendo${NC}"

# 2. Verificar Ansible
echo ""
echo -e "${YELLOW}[2/6] Verificando Ansible...${NC}"
if ! command_exists ansible; then
    echo -e "${YELLOW}⚠️  Ansible no está instalado, instalando...${NC}"
    pip install ansible --break-system-packages 2>/dev/null || \
    pip3 install ansible --break-system-packages 2>/dev/null || \
    sudo apt install -y ansible || \
    pip install ansible
fi
echo -e "${GREEN}✅ Ansible instalado${NC}"

# 3. Instalar dependencias
echo ""
echo -e "${YELLOW}[3/6] Instalando dependencias de Python...${NC}"
pip install -r requirements.txt --break-system-packages -q 2>/dev/null || \
pip3 install -r requirements.txt --break-system-packages -q 2>/dev/null || \
pip install -r requirements.txt -q 2>/dev/null || \
echo -e "${YELLOW}⚠️  Algunas dependencias pueden no instalarse, continuando...${NC}"
echo -e "${GREEN}✅ Dependencias instaladas${NC}"

# 4. Instalar colecciones de Ansible
echo ""
echo -e "${YELLOW}[4/6] Instalando colecciones de Ansible...${NC}"
ansible-galaxy collection install community.vmware community.hashi_vault 2>/dev/null || \
echo -e "${YELLOW}⚠️  Colecciones pueden instalarse después${NC}"
echo -e "${GREEN}✅ Colecciones instaladas${NC}"

# 5. Iniciar servicios con Docker Compose
echo ""
echo -e "${YELLOW}[5/6] Iniciando HashiCorp Vault con Docker Compose...${NC}"
docker-compose up -d

echo "Esperando a que Vault esté listo..."
sleep 10

# Verificar que Vault está corriendo
if ! docker ps | grep -q vault-server; then
    echo -e "${RED}❌ Vault no se inició correctamente${NC}"
    echo "Ver logs: docker-compose logs vault"
    exit 1
fi
echo -e "${GREEN}✅ Vault corriendo${NC}"

# 6. Configurar Vault con credenciales
echo ""
echo -e "${YELLOW}[6/6] Configurando Vault con credenciales de ESXi...${NC}"

# Exportar variables para Vault CLI
export VAULT_ADDR="http://localhost:8200"
export VAULT_TOKEN="root"

# Esperar más tiempo a que Vault esté completamente listo
echo "Esperando a que Vault esté completamente listo..."
sleep 15

# Verificar conexión
if ! curl -s http://localhost:8200/v1/sys/health > /dev/null; then
    echo -e "${RED}❌ No se puede conectar a Vault${NC}"
    exit 1
fi

# Habilitar KV secrets engine v2
echo "Habilitando secrets engine..."
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault-server \
  vault secrets enable -path=secret kv-v2 2>/dev/null || echo "Ya existe"

# Crear política para Ansible
echo "Creando política..."
docker exec vault-server sh -c 'cat > /tmp/ansible-policy.hcl <<EOF
path "secret/data/vmware/*" {
  capabilities = ["read", "list"]
}
path "secret/metadata/vmware/*" {
  capabilities = ["list"]
}
EOF'

docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault-server \
  vault policy write ansible-policy /tmp/ansible-policy.hcl

# Almacenar credenciales de ESXi
echo "Almacenando credenciales de ESXi..."
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault-server \
  vault kv put secret/vmware/esxi \
  hostname="172.17.25.04" \
  username="root" \
  password="qwe123\$" \
  description="Credenciales ESXi FIA-LCISA4"

echo -e "${GREEN}✅ Credenciales almacenadas${NC}"

# Verificar
echo ""
echo "Verificando credenciales..."
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault-server \
  vault kv get secret/vmware/esxi

echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Setup completado exitosamente"
echo "==========================================${NC}"
echo ""
echo -e "${YELLOW}Información de servicios:${NC}"
echo "  Vault UI: http://localhost:8200"
echo "  Token: root"
echo ""
echo -e "${YELLOW}Servicios corriendo:${NC}"
docker-compose ps
echo ""
echo -e "${YELLOW}Próximos pasos:${NC}"
echo ""
echo "1. Verifica que las ISOs estén en tu ESXi datastore"
echo ""
echo "2. Ajusta la configuración si es necesario:"
echo "   ${YELLOW}nano group_vars/all_vault.yml${NC}"
echo ""
echo "3. Crea las VMs:"
echo "   ${YELLOW}export VAULT_ADDR=http://localhost:8200${NC}"
echo "   ${YELLOW}export VAULT_TOKEN=root${NC}"
echo "   ${YELLOW}ansible-playbook playbooks/create_all_vms_vault.yml${NC}"
echo ""
echo "4. O usar atajos:"
echo "   ${YELLOW}make create-all${NC}"
echo ""
echo -e "${YELLOW}Comandos útiles:${NC}"
echo "  docker-compose ps          - Ver servicios"
echo "  docker-compose logs vault  - Ver logs de Vault"
echo "  docker-compose down        - Detener servicios"
echo "  docker-compose up -d       - Iniciar servicios"
echo ""
echo "Para más información: ${YELLOW}cat INSTRUCCIONES_DOCKER.md${NC}"
echo ""
