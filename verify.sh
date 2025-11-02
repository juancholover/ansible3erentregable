#!/bin/bash
# Script de verificación rápida

echo "=========================================="
echo "  VERIFICACIÓN DEL ENTORNO"
echo "=========================================="
echo ""

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 1. Docker
echo -e "${YELLOW}[1/6] Docker y Vault...${NC}"
if docker ps | grep -q vault-server; then
    echo -e "${GREEN}✅ Vault corriendo${NC}"
else
    echo -e "${RED}❌ Vault no está corriendo${NC}"
    echo "  Ejecuta: docker-compose up -d"
fi

# 2. Conectividad Vault
echo ""
echo -e "${YELLOW}[2/6] Conectividad con Vault...${NC}"
if curl -s http://localhost:8200/v1/sys/health > /dev/null; then
    echo -e "${GREEN}✅ Vault accesible en http://localhost:8200${NC}"
else
    echo -e "${RED}❌ No se puede conectar a Vault${NC}"
fi

# 3. Credenciales en Vault
echo ""
echo -e "${YELLOW}[3/6] Credenciales en Vault...${NC}"
CREDS=$(docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root vault-server \
  vault kv get -format=json secret/vmware/esxi 2>/dev/null | jq -r '.data.data.hostname' 2>/dev/null)

if [ "$CREDS" = "172.17.25.04" ]; then
    echo -e "${GREEN}✅ Credenciales almacenadas correctamente${NC}"
    echo "   Host: 172.17.25.04"
    echo "   Usuario: root"
    echo "   Password: *** (en Vault)"
else
    echo -e "${RED}❌ No se encuentran credenciales${NC}"
fi

# 4. Conectividad ESXi
echo ""
echo -e "${YELLOW}[4/6] Conectividad a ESXi...${NC}"
if timeout 3 bash -c "</dev/tcp/172.17.25.04/443" 2>/dev/null; then
    echo -e "${GREEN}✅ ESXi accesible en 172.17.25.04:443${NC}"
else
    echo -e "${RED}⚠️  No se puede conectar a ESXi${NC}"
    echo "   Verifica:"
    echo "   - Que estés en la misma red"
    echo "   - Firewall permite conexión"
    echo "   - ESXi está encendido"
fi

# 5. Colecciones Ansible
echo ""
echo -e "${YELLOW}[5/6] Colecciones de Ansible...${NC}"
if ansible-galaxy collection list 2>/dev/null | grep -q community.vmware; then
    echo -e "${GREEN}✅ community.vmware instalada${NC}"
else
    echo -e "${RED}❌ Falta community.vmware${NC}"
fi

if ansible-galaxy collection list 2>/dev/null | grep -q community.hashi_vault; then
    echo -e "${GREEN}✅ community.hashi_vault instalada${NC}"
else
    echo -e "${RED}❌ Falta community.hashi_vault${NC}"
fi

# 6. Dependencias Python
echo ""
echo -e "${YELLOW}[6/6] Dependencias Python...${NC}"
if python3 -c "import pyvmomi" 2>/dev/null; then
    echo -e "${GREEN}✅ pyvmomi instalado${NC}"
else
    echo -e "${RED}❌ Falta pyvmomi${NC}"
fi

if python3 -c "import hvac" 2>/dev/null; then
    echo -e "${GREEN}✅ hvac instalado${NC}"
else
    echo -e "${RED}❌ Falta hvac${NC}"
fi

# Resumen
echo ""
echo "=========================================="
echo "  RESUMEN"
echo "=========================================="
echo ""

# Verificar todo
VAULT_OK=$(docker ps | grep -q vault-server && echo "yes" || echo "no")
ESXI_OK=$(timeout 3 bash -c "</dev/tcp/172.17.25.04/443" 2>/dev/null && echo "yes" || echo "no")

if [ "$VAULT_OK" = "yes" ] && [ "$ESXI_OK" = "yes" ]; then
    echo -e "${GREEN}🎉 TODO LISTO PARA CREAR VMS${NC}"
    echo ""
    echo "Ejecuta:"
    echo -e "  ${YELLOW}export VAULT_ADDR=http://localhost:8200${NC}"
    echo -e "  ${YELLOW}export VAULT_TOKEN=root${NC}"
    echo -e "  ${YELLOW}ansible-playbook playbooks/create_all_vms_vault.yml${NC}"
elif [ "$VAULT_OK" = "yes" ]; then
    echo -e "${YELLOW}⚠️  VAULT OK PERO NO HAY CONEXIÓN A ESXI${NC}"
    echo ""
    echo "Problemas de red:"
    echo "  - Verifica que puedes hacer ping a 172.17.25.04"
    echo "  - Verifica que estás en la red correcta"
    echo "  - Verifica firewall"
    echo ""
    echo "Si quieres probar de todos modos:"
    echo -e "  ${YELLOW}export VAULT_ADDR=http://localhost:8200${NC}"
    echo -e "  ${YELLOW}export VAULT_TOKEN=root${NC}"
    echo -e "  ${YELLOW}ansible-playbook playbooks/create_all_vms_vault.yml${NC}"
else
    echo -e "${RED}❌ VAULT NO ESTÁ CORRIENDO${NC}"
    echo ""
    echo "Ejecuta:"
    echo -e "  ${YELLOW}docker-compose up -d${NC}"
    echo -e "  ${YELLOW}./start-docker.sh${NC}"
fi

echo ""
echo "=========================================="
