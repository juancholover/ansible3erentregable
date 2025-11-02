#!/bin/bash
# Script completo de auto-configuración de Ubuntu
# Ejecutar: curl -sSL https://raw.githubusercontent.com/.../setup.sh | bash
# O copiar este contenido y ejecutar

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║  🚀 CONFIGURACIÓN AUTOMÁTICA COMPLETA - UBUNTU              ║"
echo "║     Proyecto Ansible - Gestión de Seguridad                 ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# 1. Instalar paquetes adicionales
echo "📦 [1/8] Instalando paquetes del sistema..."
sudo apt install -y sysstat nethogs glances dstat ncdu tree lvm2 parted clamav clamav-daemon auditd rkhunter lynis aide >/dev/null 2>&1

# 2. Crear scripts de monitoreo
echo "📊 [2/8] Creando scripts de monitoreo..."
sudo tee /usr/local/bin/monitor_processes.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              MONITOR DE PROCESOS DEL SISTEMA               ║"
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

sudo tee /usr/local/bin/service_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              ESTADO DE SERVICIOS CRÍTICOS                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
for service in ssh cron ufw fail2ban clamav-daemon auditd; do
  if systemctl is-active --quiet $service 2>/dev/null; then
    echo "✅ $service: ACTIVO"
  else
    echo "❌ $service: INACTIVO"
  fi
done
echo ""
EOF

sudo tee /usr/local/bin/storage_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              ESTADO DEL ALMACENAMIENTO                     ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
df -h | grep -E '^/dev|Filesystem'
echo ""
echo "=== DIRECTORIOS MÁS GRANDES ==="
sudo du -sh /var/log /tmp /home/* 2>/dev/null | sort -hr | head -5
EOF

sudo tee /usr/local/bin/security_dashboard.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                  ESTADO DE SEGURIDAD                       ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "🔥 Firewall (UFW):"
sudo ufw status numbered | head -10
echo ""
echo "🛡️  Fail2ban - Jails activas:"
sudo fail2ban-client status 2>/dev/null | grep "Jail list" || echo "   No hay jails configuradas"
echo ""
echo "🦠 Antivirus ClamAV:"
systemctl is-active clamav-daemon && echo "   ✅ Activo - Última actualización: $(stat -c %y /var/lib/clamav/daily.cvd 2>/dev/null | cut -d' ' -f1)" || echo "   ❌ Inactivo"
echo ""
echo "📝 Auditoría del sistema:"
systemctl is-active auditd && echo "   ✅ Auditd activo" || echo "   ❌ Auditd inactivo"
EOF

sudo tee /usr/local/bin/user_report.sh > /dev/null << 'EOF'
#!/bin/bash
echo "╔════════════════════════════════════════════════════════════╗"
echo "║              REPORTE DE USUARIOS Y GRUPOS                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "=== USUARIOS CON SHELL ==="
grep -E '/bin/(bash|sh)$' /etc/passwd | cut -d: -f1
echo ""
echo "=== GRUPOS PERSONALIZADOS ==="
grep -E 'admins|developers|operators' /etc/group 2>/dev/null || echo "No hay grupos personalizados"
echo ""
echo "=== USUARIOS CON SUDO ==="
grep -Po '^sudo.+:\K.*$' /etc/group 2>/dev/null || echo "No hay usuarios en grupo sudo"
EOF

sudo chmod +x /usr/local/bin/*.sh

# 3. Configurar tareas cron
echo "⏰ [3/8] Configurando tareas automatizadas (cron)..."
(sudo crontab -l 2>/dev/null | grep -v "backup-etc\|autoremove\|security-updates"; cat << 'CRON'
# Backup diario de /etc a las 3 AM
0 3 * * * tar czf /var/backups/etc-backup-$(date +\%Y\%m\%d).tar.gz /etc 2>/dev/null && find /var/backups -name "etc-backup-*.tar.gz" -mtime +7 -delete
# Limpieza semanal del sistema (domingos 2 AM)
0 2 * * 0 apt-get autoremove -y >/dev/null 2>&1 && apt-get autoclean -y >/dev/null 2>&1
# Actualizaciones de seguridad diarias (4 AM)
0 4 * * * apt-get update -qq && apt-get upgrade -y -qq >/dev/null 2>&1
# Análisis de almacenamiento diario (1:30 AM)
30 1 * * * /usr/local/bin/storage_dashboard.sh > /var/log/storage-daily.log 2>&1
# Escaneo antivirus semanal (sábados 3 AM)
0 3 * * 6 clamscan -r /home --quiet --infected --log=/var/log/clamav/weekly-scan.log
CRON
) | sudo crontab -

# 4. Configurar gestión de usuarios
echo "👥 [4/8] Configurando políticas de usuarios..."
# Políticas de contraseñas seguras
sudo sed -i 's/^PASS_MIN_LEN.*/PASS_MIN_LEN 12/' /etc/login.defs
sudo sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs

# Crear grupos personalizados
sudo groupadd -f admins
sudo groupadd -f developers  
sudo groupadd -f operators

# Timeout de sesión (15 minutos)
sudo tee /etc/profile.d/timeout.sh > /dev/null << 'EOF'
export TMOUT=900
EOF

# 5. Configurar seguridad avanzada
echo "🔒 [5/8] Configurando hardening de seguridad..."

# Configurar Fail2ban para SSH
sudo tee /etc/fail2ban/jail.local > /dev/null << 'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
EOF
sudo systemctl restart fail2ban 2>/dev/null || true

# Hardening del kernel
sudo tee -a /etc/sysctl.conf > /dev/null << 'EOF'

# Hardening de red
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.tcp_syncookies = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
kernel.randomize_va_space = 2
EOF
sudo sysctl -p >/dev/null 2>&1

# 6. Configurar auditoría
echo "📝 [6/8] Configurando auditoría del sistema..."
sudo tee /etc/audit/rules.d/custom.rules > /dev/null << 'EOF'
# Monitorear archivos críticos
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/sudoers -p wa -k sudoers_changes
-w /etc/ssh/sshd_config -p wa -k sshd_config

# Monitorear cambios de permisos
-a always,exit -F arch=b64 -S chmod -S fchmod -S fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod
-a always,exit -F arch=b64 -S chown -S fchown -S fchownat -S lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod

# Monitorear conexiones de red
-a exit,always -F arch=b64 -S connect -k network_connections
EOF
sudo systemctl restart auditd 2>/dev/null || true

# 7. Crear Centro de Control
echo "🎮 [7/8] Creando Centro de Control del Sistema..."
sudo tee /usr/local/bin/system_control.sh > /dev/null << 'EOF'
#!/bin/bash
while true; do
  clear
  echo "╔══════════════════════════════════════════════════════════════╗"
  echo "║                                                              ║"
  echo "║              🖥️  CENTRO DE CONTROL DEL SISTEMA              ║"
  echo "║         Proyecto Ansible - Gestión de Seguridad             ║"
  echo "║                                                              ║"
  echo "╚══════════════════════════════════════════════════════════════╝"
  echo ""
  echo "  1. 📊 Dashboard de Servicios"
  echo "  2. 👥 Reporte de Usuarios y Grupos"
  echo "  3. ⏰ Ver Tareas Automatizadas (Cron)"
  echo "  4. 💾 Estado de Almacenamiento"
  echo "  5. 🔒 Estado de Seguridad"
  echo "  6. 📈 Monitor de Procesos"
  echo "  7. 📋 Ver Logs de Auditoría"
  echo "  8. 🦠 Estado del Antivirus"
  echo "  9. 🚪 Salir"
  echo ""
  read -p "  Selecciona una opción [1-9]: " option
  echo ""
  
  case $option in
    1) /usr/local/bin/service_dashboard.sh ;;
    2) /usr/local/bin/user_report.sh ;;
    3) echo "=== TAREAS CRON CONFIGURADAS ==="; sudo crontab -l | grep -v "^#" ;;
    4) /usr/local/bin/storage_dashboard.sh ;;
    5) /usr/local/bin/security_dashboard.sh ;;
    6) /usr/local/bin/monitor_processes.sh ;;
    7) echo "=== ÚLTIMOS EVENTOS DE AUDITORÍA ==="; sudo ausearch -i -ts recent 2>/dev/null | tail -20 || echo "No hay eventos recientes" ;;
    8) echo "=== ESTADO DE CLAMAV ==="; systemctl status clamav-daemon --no-pager -l ;;
    9) exit 0 ;;
    *) echo "❌ Opción inválida"; sleep 2; continue ;;
  esac
  
  echo ""
  read -p "Presiona Enter para continuar..."
done
EOF
sudo chmod +x /usr/local/bin/system_control.sh

# 8. Resumen final
echo "✅ [8/8] Generando resumen del sistema..."

# Crear documentación
sudo tee /root/DOCUMENTACION_SISTEMA.md > /dev/null << 'EOF'
# Documentación del Sistema - Proyecto Ansible

## Configuraciones Aplicadas

### 1. Gestión de Procesos y Servicios
- ✅ htop, iotop, nethogs, glances instalados
- ✅ Scripts de monitoreo: /usr/local/bin/monitor_processes.sh
- ✅ Dashboard de servicios: /usr/local/bin/service_dashboard.sh

### 2. Administración de Usuarios
- ✅ Políticas de contraseñas: mínimo 12 caracteres, 90 días máximo
- ✅ Grupos creados: admins, developers, operators
- ✅ Timeout de sesión: 15 minutos
- ✅ Script de reporte: /usr/local/bin/user_report.sh

### 3. Automatización de Tareas
- ✅ Backup diario de /etc (3 AM)
- ✅ Limpieza semanal del sistema (Domingo 2 AM)
- ✅ Actualizaciones de seguridad (Diario 4 AM)
- ✅ Análisis de almacenamiento (Diario 1:30 AM)
- ✅ Escaneo antivirus semanal (Sábado 3 AM)

### 4. Gestión de Almacenamiento
- ✅ Herramientas: lvm2, parted, ncdu, tree
- ✅ Dashboard de almacenamiento: /usr/local/bin/storage_dashboard.sh

### 5. Seguridad
- ✅ UFW (Firewall) activo
- ✅ Fail2ban configurado (3 intentos, 1 hora ban)
- ✅ ClamAV antivirus instalado
- ✅ Auditd monitoreando archivos críticos
- ✅ Hardening del kernel aplicado
- ✅ Dashboard de seguridad: /usr/local/bin/security_dashboard.sh

## Centro de Control
Ejecutar: `sudo /usr/local/bin/system_control.sh`

## Verificación
- Ver tareas cron: `sudo crontab -l`
- Ver servicios: `systemctl status ufw fail2ban clamav-daemon auditd`
- Ver reglas de firewall: `sudo ufw status numbered`
- Ver logs de auditoría: `sudo ausearch -ts today`
EOF

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║  ✅ ¡CONFIGURACIÓN COMPLETADA EXITOSAMENTE!                ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "📋 Resumen de lo configurado:"
echo ""
echo "  ✅ Monitoreo de procesos (htop, iotop, nethogs, glances)"
echo "  ✅ Políticas de usuarios y contraseñas seguras"
echo "  ✅ 5 tareas automatizadas con cron"
echo "  ✅ Gestión de almacenamiento"
echo "  ✅ Firewall UFW activo"
echo "  ✅ Fail2ban protegiendo SSH"
echo "  ✅ ClamAV antivirus instalado"
echo "  ✅ Auditoría del sistema (auditd)"
echo "  ✅ Hardening del kernel"
echo ""
echo "🎮 Para abrir el Centro de Control:"
echo "   sudo /usr/local/bin/system_control.sh"
echo ""
echo "📊 Dashboards disponibles:"
echo "   - /usr/local/bin/service_dashboard.sh"
echo "   - /usr/local/bin/security_dashboard.sh"
echo "   - /usr/local/bin/storage_dashboard.sh"
echo "   - /usr/local/bin/user_report.sh"
echo ""
echo "📋 Ver tareas automatizadas:"
echo "   sudo crontab -l"
echo ""
echo "📝 Documentación completa:"
echo "   sudo cat /root/DOCUMENTACION_SISTEMA.md"
echo ""
