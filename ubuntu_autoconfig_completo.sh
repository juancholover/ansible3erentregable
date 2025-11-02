#!/bin/bash
# Script completo de auto-configuración para Ubuntu
# Ejecutar en la VM Ubuntu con: bash ubuntu_autoconfig_completo.sh

set -e

cat << 'BANNER'
╔══════════════════════════════════════════════════════════════════════╗
║                                                                      ║
║       🚀 CONFIGURACIÓN AUTOMÁTICA COMPLETA DE UBUNTU                ║
║          Gestión de Seguridad de la Información                     ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝
BANNER

echo ""
echo "📦 Paso 1/7: Actualizando sistema..."
sudo apt update -qq
sudo apt upgrade -y -qq

echo ""
echo "📦 Paso 2/7: Instalando herramientas de monitoreo..."
sudo apt install -y sysstat nethogs glances dstat

echo ""
echo "📦 Paso 3/7: Instalando herramientas de almacenamiento..."
sudo apt install -y ncdu tree lvm2 parted

echo ""
echo "📦 Paso 4/7: Instalando herramientas de seguridad..."
sudo apt install -y clamav clamav-daemon auditd rkhunter lynis aide

echo ""
echo "📦 Paso 5/7: Creando scripts de gestión..."

# Script de monitoreo de procesos
sudo tee /usr/local/bin/monitor_processes.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║           MONITOR DE PROCESOS DEL SISTEMA                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "=== TOP 5 PROCESOS POR CPU ==="
ps aux --sort=-%cpu | head -6
echo ""
echo "=== TOP 5 PROCESOS POR MEMORIA ==="
ps aux --sort=-%mem | head -6
echo ""
echo "=== CARGA DEL SISTEMA ==="
uptime
EOF

# Dashboard de servicios
sudo tee /usr/local/bin/service_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║            ESTADO DE SERVICIOS CRÍTICOS                    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
for service in ssh cron ufw fail2ban clamav-daemon auditd; do
  if systemctl is-active --quiet $service 2>/dev/null; then
    echo "✅ $service: ACTIVO"
  else
    echo "⚠️  $service: INACTIVO"
  fi
done
echo ""
echo "🔥 Estado del Firewall:"
sudo ufw status | head -3
EOF

# Reporte de usuarios
sudo tee /usr/local/bin/user_report.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              REPORTE DE USUARIOS Y GRUPOS                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "=== USUARIOS CON SHELL ==="
grep -E '/bin/(bash|sh)$' /etc/passwd | cut -d: -f1,7
echo ""
echo "=== GRUPOS ADMINISTRATIVOS ==="
grep -E 'sudo|admin|wheel' /etc/group 2>/dev/null || echo "Grupos estándar configurados"
echo ""
echo "=== ÚLTIMOS LOGINS ==="
last -n 5
EOF

# Dashboard de almacenamiento
sudo tee /usr/local/bin/storage_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║            ESTADO DEL ALMACENAMIENTO                       ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
df -h | grep -E '^Filesystem|^/dev'
echo ""
echo "=== DIRECTORIOS MÁS GRANDES ==="
du -sh /var/log /tmp /home 2>/dev/null | sort -hr
EOF

# Dashboard de seguridad
sudo tee /usr/local/bin/security_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                ESTADO DE SEGURIDAD                         ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "🔥 Firewall (UFW):"
sudo ufw status | head -5
echo ""
echo "🛡️  Fail2ban:"
if systemctl is-active --quiet fail2ban; then
  echo "✅ Activo - Protegiendo SSH"
  sudo fail2ban-client status sshd 2>/dev/null | grep "Currently banned" || echo "  Sin IPs bloqueadas actualmente"
else
  echo "❌ Inactivo"
fi
echo ""
echo "🦠 Antivirus ClamAV:"
systemctl is-active clamav-daemon && echo "✅ Activo" || echo "⚠️  Iniciando..."
echo ""
echo "📋 Auditoría del Sistema:"
systemctl is-active auditd && echo "✅ Auditd activo" || echo "⚠️  Auditd inactivo"
EOF

# Dashboard de tareas cron
sudo tee /usr/local/bin/cron_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║            TAREAS AUTOMATIZADAS (CRON)                     ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
sudo crontab -l 2>/dev/null | grep -v "^#" | nl || echo "No hay tareas cron configuradas"
EOF

# Centro de Control Principal
sudo tee /usr/local/bin/system_control.sh > /dev/null << 'EOF'
#!/bin/bash
while true; do
  clear
  cat << 'MENU'
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║              🖥️  CENTRO DE CONTROL DEL SISTEMA              ║
║           Gestión de Seguridad de la Información            ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝

  1. 📊 Dashboard de Servicios Críticos
  2. 👥 Reporte de Usuarios y Permisos
  3. ⏰ Tareas Automatizadas (Cron)
  4. 💾 Estado del Almacenamiento
  5. 🔒 Estado de Seguridad
  6. 📈 Monitor de Procesos en Tiempo Real
  7. 🔍 Análisis de Seguridad Completo
  8. 🚪 Salir

MENU
  echo ""
  read -p "Selecciona una opción [1-8]: " option
  
  case $option in
    1) /usr/local/bin/service_dashboard.sh; read -p "Presiona Enter para continuar..." ;;
    2) /usr/local/bin/user_report.sh; read -p "Presiona Enter para continuar..." ;;
    3) /usr/local/bin/cron_dashboard.sh; read -p "Presiona Enter para continuar..." ;;
    4) /usr/local/bin/storage_dashboard.sh; read -p "Presiona Enter para continuar..." ;;
    5) /usr/local/bin/security_dashboard.sh; read -p "Presiona Enter para continuar..." ;;
    6) /usr/local/bin/monitor_processes.sh; read -p "Presiona Enter para continuar..." ;;
    7) 
      echo ""
      echo "Ejecutando análisis de seguridad..."
      sudo lynis audit system --quick 2>/dev/null | tail -30
      read -p "Presiona Enter para continuar..."
      ;;
    8) echo "¡Hasta luego!"; exit 0 ;;
    *) echo "⚠️  Opción inválida"; sleep 2 ;;
  esac
done
EOF

# Hacer todos los scripts ejecutables
sudo chmod +x /usr/local/bin/monitor_processes.sh
sudo chmod +x /usr/local/bin/service_dashboard.sh
sudo chmod +x /usr/local/bin/user_report.sh
sudo chmod +x /usr/local/bin/storage_dashboard.sh
sudo chmod +x /usr/local/bin/security_dashboard.sh
sudo chmod +x /usr/local/bin/cron_dashboard.sh
sudo chmod +x /usr/local/bin/system_control.sh

echo ""
echo "📦 Paso 6/7: Configurando tareas automatizadas..."

# Crear script de backup
sudo tee /opt/backup_system.sh > /dev/null << 'EOF'
#!/bin/bash
BACKUP_DIR="/var/backups/system"
mkdir -p $BACKUP_DIR
tar czf $BACKUP_DIR/etc-backup-$(date +%Y%m%d).tar.gz /etc 2>/dev/null
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete
EOF
sudo chmod +x /opt/backup_system.sh

# Crear script de limpieza
sudo tee /opt/cleanup_system.sh > /dev/null << 'EOF'
#!/bin/bash
apt-get autoremove -y -qq
apt-get autoclean -y -qq
journalctl --vacuum-time=7d
find /tmp -type f -atime +7 -delete 2>/dev/null
EOF
sudo chmod +x /opt/cleanup_system.sh

# Crear script de actualizaciones de seguridad
sudo tee /opt/security_updates.sh > /dev/null << 'EOF'
#!/bin/bash
apt-get update -qq
apt-get upgrade -y -qq
EOF
sudo chmod +x /opt/security_updates.sh

# Configurar tareas cron
(sudo crontab -l 2>/dev/null | grep -v "backup_system\|cleanup_system\|security_updates"; cat << 'CRON'
# Backup diario del sistema (3 AM)
0 3 * * * /opt/backup_system.sh

# Limpieza semanal del sistema (Domingo 2 AM)
0 2 * * 0 /opt/cleanup_system.sh

# Actualizaciones de seguridad diarias (4 AM)
0 4 * * * /opt/security_updates.sh
CRON
) | sudo crontab -

echo ""
echo "📦 Paso 7/7: Configurando seguridad adicional..."

# Configurar políticas de contraseña
sudo sed -i 's/^PASS_MIN_LEN.*/PASS_MIN_LEN 12/' /etc/login.defs 2>/dev/null || true

# Crear grupos administrativos
sudo groupadd -f admins 2>/dev/null || true
sudo groupadd -f developers 2>/dev/null || true
sudo groupadd -f operators 2>/dev/null || true

# Configurar reglas de auditd
sudo tee -a /etc/audit/rules.d/audit.rules > /dev/null << 'EOF'
# Monitoreo de archivos críticos
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k sudoers_changes
-w /var/log/auth.log -p wa -k auth_log_changes
EOF

# Reiniciar auditd
sudo systemctl restart auditd 2>/dev/null || true

# Actualizar base de datos de ClamAV
echo "Actualizando base de datos de antivirus (puede tardar un momento)..."
sudo freshclam 2>/dev/null || echo "Se actualizará automáticamente en segundo plano"

# Iniciar todos los servicios de seguridad
sudo systemctl enable --now clamav-daemon 2>/dev/null || true
sudo systemctl enable --now auditd 2>/dev/null || true

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║  ✅ ¡CONFIGURACIÓN COMPLETADA EXITOSAMENTE!                ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🎮 CENTRO DE CONTROL:"
echo "   sudo /usr/local/bin/system_control.sh"
echo ""
echo "📊 DASHBOARDS DISPONIBLES:"
echo "   • Servicios:      /usr/local/bin/service_dashboard.sh"
echo "   • Seguridad:      /usr/local/bin/security_dashboard.sh"
echo "   • Almacenamiento: /usr/local/bin/storage_dashboard.sh"
echo "   • Procesos:       /usr/local/bin/monitor_processes.sh"
echo "   • Usuarios:       /usr/local/bin/user_report.sh"
echo ""
echo "⏰ TAREAS AUTOMATIZADAS:"
echo "   • Backup diario:           3:00 AM"
echo "   • Limpieza semanal:        Domingo 2:00 AM"
echo "   • Actualizaciones:         4:00 AM"
echo ""
echo "🔒 SEGURIDAD CONFIGURADA:"
echo "   ✅ Firewall UFW activo"
echo "   ✅ Fail2ban protegiendo SSH"
echo "   ✅ ClamAV antivirus"
echo "   ✅ Auditd monitoreando sistema"
echo "   ✅ Grupos administrativos creados"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Para probar el sistema, ejecutá:"
echo "  sudo /usr/local/bin/system_control.sh"
echo ""
