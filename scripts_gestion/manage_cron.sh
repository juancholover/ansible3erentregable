#!/bin/bash
# Script de Gestión de Tareas Cron - CREAR y MODIFICAR

if [ "$EUID" -ne 0 ]; then 
  echo "❌ Este script debe ejecutarse como root (sudo)"
  exit 1
fi

while true; do
  clear
  cat << 'MENU'
╔════════════════════════════════════════════════╗
║     ⏰ GESTIÓN DE TAREAS CRON                 ║
╚════════════════════════════════════════════════╝

1. ➕ Añadir tarea cron
2. 📋 Ver tareas cron actuales
3. ✏️  Editar crontab
4. ❌ Eliminar todas las tareas cron
5. 📦 Backup diario (ejemplo predefinido)
6. 🧹 Limpieza semanal (ejemplo predefinido)
7. 🔄 Actualizaciones automáticas (ejemplo predefinido)
8. 🚪 Volver

AYUDA:
* * * * * comando
│ │ │ │ │
│ │ │ │ └─ Día semana (0-6, 0=Domingo)
│ │ │ └─── Mes (1-12)
│ │ └───── Día del mes (1-31)
│ └─────── Hora (0-23)
└───────── Minuto (0-59)

MENU
  read -p "Opción [1-8]: " opt
  
  case $opt in
    1)
      echo ""
      echo "Ejemplos de programación:"
      echo "  */5 * * * *     - Cada 5 minutos"
      echo "  0 2 * * *       - Diariamente a las 2 AM"
      echo "  0 2 * * 0       - Cada domingo a las 2 AM"
      echo "  0 0 1 * *       - Primer día de cada mes"
      echo ""
      read -p "Expresión cron (ej: 0 3 * * *): " cron_time
      read -p "Comando a ejecutar: " command
      
      (crontab -l 2>/dev/null; echo "${cron_time} ${command}") | crontab -
      echo "✅ Tarea cron añadida: ${cron_time} ${command}"
      sleep 3
      ;;
    2)
      echo "═══ TAREAS CRON ACTUALES ═══"
      crontab -l 2>/dev/null | grep -v "^#" | nl || echo "No hay tareas configuradas"
      read -p "Presiona Enter..."
      ;;
    3)
      crontab -e
      ;;
    4)
      read -p "¿Estás seguro? (s/n): " confirm
      if [ "$confirm" = "s" ]; then
        crontab -r
        echo "✅ Todas las tareas cron eliminadas"
      fi
      sleep 2
      ;;
    5)
      echo "Añadiendo backup diario a las 3 AM..."
      
      cat > /opt/backup_diario.sh <<'EOF'
#!/bin/bash
BACKUP_DIR="/var/backups/sistema"
mkdir -p $BACKUP_DIR
tar czf $BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S).tar.gz \
  /etc /home /var/log 2>/dev/null
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete
EOF
      chmod +x /opt/backup_diario.sh
      
      (crontab -l 2>/dev/null; echo "0 3 * * * /opt/backup_diario.sh") | crontab -
      echo "✅ Backup diario configurado (3 AM)"
      sleep 2
      ;;
    6)
      echo "Añadiendo limpieza semanal (Domingo 2 AM)..."
      
      cat > /opt/limpieza_semanal.sh <<'EOF'
#!/bin/bash
apt-get autoremove -y
apt-get autoclean -y
journalctl --vacuum-time=7d
find /tmp -type f -atime +7 -delete 2>/dev/null
EOF
      chmod +x /opt/limpieza_semanal.sh
      
      (crontab -l 2>/dev/null; echo "0 2 * * 0 /opt/limpieza_semanal.sh") | crontab -
      echo "✅ Limpieza semanal configurada (Domingo 2 AM)"
      sleep 2
      ;;
    7)
      echo "Añadiendo actualizaciones automáticas (4 AM)..."
      
      cat > /opt/actualizaciones.sh <<'EOF'
#!/bin/bash
apt-get update -qq
apt-get upgrade -y -qq
apt-get dist-upgrade -y -qq
EOF
      chmod +x /opt/actualizaciones.sh
      
      (crontab -l 2>/dev/null; echo "0 4 * * * /opt/actualizaciones.sh") | crontab -
      echo "✅ Actualizaciones automáticas configuradas (4 AM)"
      sleep 2
      ;;
    8)
      exit 0
      ;;
  esac
done
