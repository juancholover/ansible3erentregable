#!/bin/bash
# Script de configuración completa para Ubuntu
# Ejecutar con: sudo bash este_script.sh

echo "🚀 Configuración Completa de Ubuntu - Iniciando..."

# Actualizar sistema
apt update && apt upgrade -y

# Instalar herramientas de monitoreo
apt install -y htop iotop nethogs sysstat

# Configurar políticas de contraseñas
apt install -y libpam-pwquality
sed -i 's/^# minlen.*/minlen = 12/' /etc/security/pwquality.conf
sed -i 's/^# dcredit.*/dcredit = -1/' /etc/security/pwquality.conf
sed -i 's/^# ucredit.*/ucredit = -1/' /etc/security/pwquality.conf
sed -i 's/^# lcredit.*/lcredit = -1/' /etc/security/pwquality.conf
sed -i 's/^# ocredit.*/ocredit = -1/' /etc/security/pwquality.conf

# Crear grupos
groupadd -f admins
groupadd -f developers
groupadd -f operators

# Configurar sudo para grupo admins
echo "%admins ALL=(ALL:ALL) ALL" > /etc/sudoers.d/admins

# Timeout de sesión SSH
echo "ClientAliveInterval 300" >> /etc/ssh/sshd_config
echo "ClientAliveCountMax 2" >> /etc/ssh/sshd_config
echo "MaxAuthTries 3" >> /etc/ssh/sshd_config
echo "PermitRootLogin no" >> /etc/ssh/sshd_config
systemctl restart sshd

# Instalar herramientas de almacenamiento
apt install -y lvm2 parted xfsprogs quota

# Instalar seguridad
apt install -y ufw fail2ban clamav clamav-daemon auditd aide lynis rkhunter

# Configurar firewall
ufw --force enable
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw limit ssh

# Configurar fail2ban
systemctl enable fail2ban
systemctl start fail2ban

# Configurar ClamAV
systemctl enable clamav-daemon
systemctl start clamav-daemon
freshclam

# Configurar auditd
systemctl enable auditd
systemctl start auditd

# Hardening del kernel
cat >> /etc/sysctl.conf << 'EOFK'
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.rp_filter = 1
kernel.randomize_va_space = 2
EOFK
sysctl -p

# Crear scripts de monitoreo
cat > /usr/local/bin/monitor_processes.sh << 'EOFMON'
#!/bin/bash
echo "=== Top 5 Procesos por CPU ==="
ps aux --sort=-%cpu | head -6
echo ""
echo "=== Top 5 Procesos por Memoria ==="
ps aux --sort=-%mem | head -6
EOFMON
chmod +x /usr/local/bin/monitor_processes.sh

cat > /usr/local/bin/service_dashboard.sh << 'EOFDASH'
#!/bin/bash
echo "╔════════════════════════════════════════════════╗"
echo "║     ESTADO DE SERVICIOS CRÍTICOS              ║"
echo "╚════════════════════════════════════════════════╝"
echo ""
for service in ssh ufw fail2ban clamav-daemon auditd; do
    if systemctl is-active --quiet $service; then
        echo "✅ $service: ACTIVO"
    else
        echo "❌ $service: INACTIVO"
    fi
done
EOFDASH
chmod +x /usr/local/bin/service_dashboard.sh

cat > /usr/local/bin/security_dashboard.sh << 'EOFSEC'
#!/bin/bash
echo "╔════════════════════════════════════════════════╗"
echo "║     DASHBOARD DE SEGURIDAD                     ║"
echo "╚════════════════════════════════════════════════╝"
echo ""
echo "🔥 Estado del Firewall:"
ufw status | head -5
echo ""
echo "🚫 Fail2ban - IPs Bloqueadas:"
fail2ban-client status sshd 2>/dev/null | grep "Banned" || echo "Ninguna IP bloqueada"
echo ""
echo "🦠 ClamAV:"
systemctl is-active clamav-daemon && echo "✅ Antivirus activo" || echo "❌ Antivirus inactivo"
EOFSEC
chmod +x /usr/local/bin/security_dashboard.sh

cat > /usr/local/bin/storage_dashboard.sh << 'EOFSTO'
#!/bin/bash
echo "╔════════════════════════════════════════════════╗"
echo "║     ANÁLISIS DE ALMACENAMIENTO                 ║"
echo "╚════════════════════════════════════════════════╝"
echo ""
df -h | grep -v tmpfs | grep -v loop
echo ""
echo "Top 10 Directorios más grandes:"
du -sh /* 2>/dev/null | sort -rh | head -10
EOFSTO
chmod +x /usr/local/bin/storage_dashboard.sh

# Crear Centro de Control
cat > /usr/local/bin/system_control.sh << 'EOFCTL'
#!/bin/bash
while true; do
    clear
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║                                                            ║"
    echo "║          🎮 CENTRO DE CONTROL DEL SISTEMA                 ║"
    echo "║                                                            ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo ""
    echo "  1) 📊 Monitoreo de Procesos"
    echo "  2) 🔧 Estado de Servicios"
    echo "  3) 🔒 Dashboard de Seguridad"
    echo "  4) 💾 Análisis de Almacenamiento"
    echo "  5) 📋 Tareas Programadas (Cron)"
    echo "  6) 👥 Información de Usuarios"
    echo "  7) 🔥 Estado del Firewall"
    echo "  0) ❌ Salir"
    echo ""
    read -p "Selecciona una opción: " opcion
    
    case $opcion in
        1) /usr/local/bin/monitor_processes.sh; read -p "Presiona Enter..." ;;
        2) /usr/local/bin/service_dashboard.sh; read -p "Presiona Enter..." ;;
        3) /usr/local/bin/security_dashboard.sh; read -p "Presiona Enter..." ;;
        4) /usr/local/bin/storage_dashboard.sh; read -p "Presiona Enter..." ;;
        5) crontab -l 2>/dev/null || echo "No hay tareas programadas"; read -p "Presiona Enter..." ;;
        6) echo "Usuarios del sistema:"; cut -d: -f1,3,6 /etc/passwd | grep -v nologin | column -t -s:; read -p "Presiona Enter..." ;;
        7) ufw status verbose; read -p "Presiona Enter..." ;;
        0) exit 0 ;;
        *) echo "Opción inválida"; sleep 1 ;;
    esac
done
EOFCTL
chmod +x /usr/local/bin/system_control.sh

# Crear tareas automatizadas
cat > /usr/local/bin/backup_automation.sh << 'EOFBACK'
#!/bin/bash
BACKUP_DIR="/var/backups/system"
mkdir -p $BACKUP_DIR
DATE=$(date +%Y%m%d_%H%M%S)
tar czf $BACKUP_DIR/backup_$DATE.tar.gz /etc /home 2>/dev/null
find $BACKUP_DIR -name "backup_*.tar.gz" -mtime +7 -delete
EOFBACK
chmod +x /usr/local/bin/backup_automation.sh

cat > /usr/local/bin/system_cleanup.sh << 'EOFCLEAN'
#!/bin/bash
apt autoremove -y
apt autoclean -y
journalctl --vacuum-time=7d
find /tmp -type f -atime +7 -delete 2>/dev/null
EOFCLEAN
chmod +x /usr/local/bin/system_cleanup.sh

cat > /usr/local/bin/security_updates.sh << 'EOFSUP'
#!/bin/bash
apt update
apt upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"
EOFSUP
chmod +x /usr/local/bin/security_updates.sh

# Programar tareas cron
(crontab -l 2>/dev/null; echo "0 3 * * * /usr/local/bin/backup_automation.sh") | crontab -
(crontab -l 2>/dev/null; echo "0 2 * * 0 /usr/local/bin/system_cleanup.sh") | crontab -
(crontab -l 2>/dev/null; echo "0 4 * * * /usr/local/bin/security_updates.sh") | crontab -
(crontab -l 2>/dev/null; echo "0 * * * * /usr/local/bin/monitor_processes.sh > /var/log/process_monitor.log") | crontab -

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                                                            ║"
echo "║  ✅ CONFIGURACIÓN COMPLETADA EXITOSAMENTE                 ║"
echo "║                                                            ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "🎮 Centro de Control instalado. Ejecutá:"
echo "   sudo /usr/local/bin/system_control.sh"
echo ""
echo "📊 Dashboards disponibles:"
echo "   /usr/local/bin/service_dashboard.sh"
echo "   /usr/local/bin/security_dashboard.sh"
echo "   /usr/local/bin/storage_dashboard.sh"
echo ""
echo "📋 Tareas programadas:"
echo "   - Backup diario a las 3:00 AM"
echo "   - Limpieza semanal domingos 2:00 AM"
echo "   - Actualizaciones de seguridad diarias 4:00 AM"
echo "   - Monitoreo de procesos cada hora"
echo ""
echo "🔥 Seguridad configurada:"
echo "   - Firewall UFW activo"
echo "   - Fail2ban protegiendo SSH"
echo "   - ClamAV antivirus activo"
echo "   - Auditd monitoreando cambios"
echo ""
