#!/bin/bash
# Centro de Control Completo - Visualización + Gestión

if [ "$EUID" -ne 0 ]; then 
  echo "⚠️  Algunas funciones requieren privilegios root"
  echo "Ejecuta: sudo $0"
  exit 1
fi

SCRIPT_DIR="/home/aploi/ansible-so/scripts_gestion"

while true; do
  clear
  cat << 'MENU'
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║          🖥️  CENTRO DE CONTROL DEL SISTEMA                  ║
║       Gestión de Seguridad de la Información                ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝

┌────────────────────────────────────────────────────────────┐
│                   📊 VISUALIZACIÓN                         │
└────────────────────────────────────────────────────────────┘

  1. 📊 Dashboard de Servicios (ver estado)
  2. 👥 Reporte de Usuarios (ver lista)
  3. ⏰ Tareas Automatizadas (ver cron)
  4. 💾 Estado del Almacenamiento
  5. 🔒 Estado de Seguridad
  6. 📈 Monitor de Procesos

┌────────────────────────────────────────────────────────────┐
│                   🔧 GESTIÓN ACTIVA                        │
└────────────────────────────────────────────────────────────┘

  7. 🔧 Gestionar Servicios (crear, iniciar, detener)
  8. 👤 Gestionar Usuarios (crear, modificar, permisos)
  9. ⏰ Gestionar Tareas Cron (añadir, eliminar)
 10. 🔐 Aplicar Seguridad (firewall, ssh, fail2ban)

┌────────────────────────────────────────────────────────────┐
│                   🛠️  UTILIDADES                           │
└────────────────────────────────────────────────────────────┘

 11. 📦 Actualizar sistema
 12. 🧹 Limpiar sistema
 13. 💾 Backup manual
 14. 🚪 Salir

MENU
  echo ""
  read -p "Selecciona una opción [1-14]: " option
  
  case $option in
    1)
      /usr/local/bin/service_dashboard.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    2)
      /usr/local/bin/user_report.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    3)
      /usr/local/bin/cron_dashboard.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    4)
      /usr/local/bin/storage_dashboard.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    5)
      /usr/local/bin/security_dashboard.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    6)
      /usr/local/bin/monitor_processes.sh 2>/dev/null || echo "Script no encontrado"
      read -p "Presiona Enter..."
      ;;
    7)
      if [ -f "$SCRIPT_DIR/manage_services.sh" ]; then
        bash "$SCRIPT_DIR/manage_services.sh"
      else
        echo "❌ Script no encontrado en $SCRIPT_DIR/manage_services.sh"
        read -p "Presiona Enter..."
      fi
      ;;
    8)
      if [ -f "$SCRIPT_DIR/manage_users.sh" ]; then
        bash "$SCRIPT_DIR/manage_users.sh"
      else
        echo "❌ Script no encontrado en $SCRIPT_DIR/manage_users.sh"
        read -p "Presiona Enter..."
      fi
      ;;
    9)
      if [ -f "$SCRIPT_DIR/manage_cron.sh" ]; then
        bash "$SCRIPT_DIR/manage_cron.sh"
      else
        echo "❌ Script no encontrado en $SCRIPT_DIR/manage_cron.sh"
        read -p "Presiona Enter..."
      fi
      ;;
    10)
      if [ -f "$SCRIPT_DIR/manage_security.sh" ]; then
        bash "$SCRIPT_DIR/manage_security.sh"
      else
        echo "❌ Script no encontrado en $SCRIPT_DIR/manage_security.sh"
        read -p "Presiona Enter..."
      fi
      ;;
    11)
      echo "📦 Actualizando sistema..."
      apt-get update -qq && apt-get upgrade -y
      echo "✅ Sistema actualizado"
      read -p "Presiona Enter..."
      ;;
    12)
      echo "🧹 Limpiando sistema..."
      apt-get autoremove -y
      apt-get autoclean -y
      journalctl --vacuum-time=7d
      echo "✅ Sistema limpio"
      read -p "Presiona Enter..."
      ;;
    13)
      echo "💾 Creando backup..."
      mkdir -p /var/backups/manual
      tar czf /var/backups/manual/backup-$(date +%Y%m%d-%H%M%S).tar.gz /etc /home 2>/dev/null
      echo "✅ Backup creado en /var/backups/manual/"
      ls -lh /var/backups/manual/ | tail -1
      read -p "Presiona Enter..."
      ;;
    14)
      echo "👋 ¡Hasta luego!"
      exit 0
      ;;
    *)
      echo "⚠️  Opción inválida"
      sleep 1
      ;;
  esac
done
