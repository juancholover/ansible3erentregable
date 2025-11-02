#!/bin/bash
# Script de Gestión de Servicios - CREAR y MODIFICAR

if [ "$EUID" -ne 0 ]; then 
  echo "❌ Este script debe ejecutarse como root (sudo)"
  exit 1
fi

while true; do
  clear
  cat << 'MENU'
╔════════════════════════════════════════════════╗
║     🔧 GESTIÓN DE SERVICIOS                   ║
╚════════════════════════════════════════════════╝

1. ▶️  Iniciar un servicio
2. ⏸️  Detener un servicio
3. 🔄 Reiniciar un servicio
4. ✅ Habilitar servicio al inicio
5. ❌ Deshabilitar servicio al inicio
6. 🆕 Crear un nuevo servicio systemd
7. 📊 Ver estado de un servicio
8. 📋 Listar todos los servicios
9. 🚪 Volver

MENU
  read -p "Opción [1-9]: " opt
  
  case $opt in
    1)
      read -p "Nombre del servicio: " service
      systemctl start "$service"
      echo "✅ Servicio $service iniciado"
      sleep 2
      ;;
    2)
      read -p "Nombre del servicio: " service
      systemctl stop "$service"
      echo "⏸️  Servicio $service detenido"
      sleep 2
      ;;
    3)
      read -p "Nombre del servicio: " service
      systemctl restart "$service"
      echo "🔄 Servicio $service reiniciado"
      sleep 2
      ;;
    4)
      read -p "Nombre del servicio: " service
      systemctl enable "$service"
      echo "✅ Servicio $service habilitado al inicio"
      sleep 2
      ;;
    5)
      read -p "Nombre del servicio: " service
      systemctl disable "$service"
      echo "❌ Servicio $service deshabilitado del inicio"
      sleep 2
      ;;
    6)
      read -p "Nombre del nuevo servicio: " service_name
      read -p "Descripción: " desc
      read -p "Comando a ejecutar: " cmd
      
      cat > /etc/systemd/system/${service_name}.service <<EOF
[Unit]
Description=${desc}
After=network.target

[Service]
Type=simple
ExecStart=${cmd}
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
      
      systemctl daemon-reload
      echo "✅ Servicio ${service_name} creado"
      echo "Para iniciarlo: systemctl start ${service_name}"
      echo "Para habilitarlo: systemctl enable ${service_name}"
      read -p "Presiona Enter..."
      ;;
    7)
      read -p "Nombre del servicio: " service
      systemctl status "$service"
      read -p "Presiona Enter..."
      ;;
    8)
      systemctl list-units --type=service --all | less
      ;;
    9)
      exit 0
      ;;
  esac
done
