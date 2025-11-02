#!/bin/bash
# Script de inicio rápido para el proyecto Ansible

echo "=========================================="
echo "  Proyecto Ansible - Automatización VMs"
echo "=========================================="
echo ""

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Función para verificar si un comando existe
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Verificar Ansible
echo -e "${YELLOW}[1/4] Verificando Ansible...${NC}"
if command_exists ansible; then
    ansible_version=$(ansible --version | head -n1)
    echo -e "${GREEN}✅ Ansible instalado: $ansible_version${NC}"
else
    echo -e "${RED}❌ Ansible no está instalado${NC}"
    read -p "¿Deseas instalarlo ahora? (s/n): " install_ansible
    if [[ $install_ansible == "s" || $install_ansible == "S" ]]; then
        pip install ansible
    else
        echo "Por favor instala Ansible primero: pip install ansible"
        exit 1
    fi
fi

# Verificar Python
echo -e "${YELLOW}[2/4] Verificando Python...${NC}"
if command_exists python3; then
    python_version=$(python3 --version)
    echo -e "${GREEN}✅ Python instalado: $python_version${NC}"
else
    echo -e "${RED}❌ Python 3 no está instalado${NC}"
    exit 1
fi

# Instalar dependencias
echo -e "${YELLOW}[3/4] Instalando dependencias...${NC}"
if [ -f "requirements.txt" ]; then
    pip install -r requirements.txt -q
    echo -e "${GREEN}✅ Dependencias de Python instaladas${NC}"
fi

echo "Instalando colección VMware de Ansible..."
ansible-galaxy collection install community.vmware
echo -e "${GREEN}✅ Colección VMware instalada${NC}"

# Verificar configuración
echo -e "${YELLOW}[4/4] Verificando estructura del proyecto...${NC}"

directories=("inventories" "group_vars" "host_vars" "roles" "playbooks")
all_exist=true

for dir in "${directories[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✅ $dir/${NC}"
    else
        echo -e "${RED}❌ $dir/ no existe${NC}"
        all_exist=false
    fi
done

if [ "$all_exist" = false ]; then
    echo -e "${RED}Error: Faltan directorios del proyecto${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=========================================="
echo "  ✅ Configuración completada"
echo "==========================================${NC}"
echo ""
echo "Próximos pasos:"
echo ""
echo "1. Configura tus credenciales:"
echo "   ${YELLOW}nano group_vars/all.yml${NC}"
echo ""
echo "2. Verifica la configuración:"
echo "   ${YELLOW}ansible-playbook playbooks/verify_setup.yml${NC}"
echo ""
echo "3. Crea las VMs:"
echo "   ${YELLOW}ansible-playbook playbooks/create_all_vms.yml${NC}"
echo ""
echo "Comandos útiles:"
echo "   ${YELLOW}make help${NC}              - Ver todos los comandos disponibles"
echo "   ${YELLOW}make check${NC}             - Verificar sintaxis"
echo "   ${YELLOW}make create-all${NC}        - Crear todas las VMs"
echo ""
echo "Para más información: ${YELLOW}cat README.md${NC}"
echo ""
