#!/bin/bash
# Script para ejecutar en Ubuntu y auto-configurarse con Ansible

echo "╔══════════════════════════════════════════════════════════════════════╗"
echo "║                                                                      ║"
echo "║  🎯 AUTO-CONFIGURACIÓN ANSIBLE DE UBUNTU                            ║"
echo "║                                                                      ║"
echo "╚══════════════════════════════════════════════════════════════════════╝"
echo ""

# Verificar que estamos en Ubuntu
if [ ! -f /etc/lsb-release ]; then
    echo "❌ Este script debe ejecutarse en Ubuntu"
    exit 1
fi

echo "📦 Instalando Ansible..."
sudo apt update -qq
sudo apt install -y ansible git

echo ""
echo "📥 Descargando playbook de configuración..."

# Crear directorio temporal
mkdir -p /tmp/ansible-config
cd /tmp/ansible-config

# Crear el playbook localmente (sin necesidad de git)
cat > local.yml << 'ENDPLAYBOOK'
$(cat /home/aploi/ansible-so/playbooks/ubuntu_autoconfig.yml)
ENDPLAYBOOK

echo ""
echo "🚀 Ejecutando configuración completa..."
echo "   Esto tomará 5-10 minutos..."
echo ""

# Ejecutar el playbook localmente
sudo ansible-playbook local.yml

if [ $? -eq 0 ]; then
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║  ✅ ¡CONFIGURACIÓN COMPLETADA EXITOSAMENTE!                 ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
    echo "🎮 Para abrir el Centro de Control:"
    echo "   sudo /usr/local/bin/system_control.sh"
    echo ""
    echo "📊 Dashboards disponibles:"
    echo "   /usr/local/bin/service_dashboard.sh"
    echo "   /usr/local/bin/security_dashboard.sh"
    echo "   /usr/local/bin/storage_dashboard.sh"
    echo ""
else
    echo "❌ Hubo errores en la configuración"
    exit 1
fi
