#!/bin/bash
# Script de Hardening de Seguridad - APLICAR CONFIGURACIONES

if [ "$EUID" -ne 0 ]; then 
  echo "❌ Este script debe ejecutarse como root (sudo)"
  exit 1
fi

while true; do
  clear
  cat << 'MENU'
╔════════════════════════════════════════════════╗
║     🔒 GESTIÓN DE SEGURIDAD                   ║
╚════════════════════════════════════════════════╝

1. 🔥 Configurar Firewall UFW
2. 🛡️  Configurar Fail2ban
3. 🔐 Hardening SSH
4. 🦠 Configurar ClamAV (Antivirus)
5. 📋 Configurar Auditd
6. 🔒 Aplicar políticas de contraseñas fuertes
7. 🚫 Deshabilitar servicios innecesarios
8. 📊 Análisis de seguridad con Lynis
9. 🔍 Escaneo de rootkits
10. 🚪 Volver

MENU
  read -p "Opción [1-10]: " opt
  
  case $opt in
    1)
      echo "Configurando UFW..."
      ufw --force reset
      ufw default deny incoming
      ufw default allow outgoing
      ufw allow 22/tcp comment 'SSH'
      ufw allow 80/tcp comment 'HTTP'
      ufw allow 443/tcp comment 'HTTPS'
      ufw --force enable
      
      echo ""
      echo "✅ Firewall UFW configurado:"
      ufw status numbered
      read -p "Presiona Enter..."
      ;;
    2)
      echo "Configurando Fail2ban..."
      
      cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
EOF
      
      systemctl restart fail2ban
      echo "✅ Fail2ban configurado (3 intentos, 1 hora ban)"
      sleep 2
      ;;
    3)
      echo "Aplicando hardening SSH..."
      
      cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
      
      sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
      sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
      sed -i 's/#MaxAuthTries 6/MaxAuthTries 3/' /etc/ssh/sshd_config
      
      echo "Protocol 2" >> /etc/ssh/sshd_config
      echo "X11Forwarding no" >> /etc/ssh/sshd_config
      
      systemctl restart sshd
      
      echo "✅ SSH configurado:"
      echo "  • PermitRootLogin: no"
      echo "  • MaxAuthTries: 3"
      echo "  • Protocol: 2"
      echo "  • X11Forwarding: no"
      sleep 3
      ;;
    4)
      echo "Configurando ClamAV..."
      
      systemctl stop clamav-freshclam
      freshclam
      systemctl start clamav-freshclam
      systemctl enable clamav-daemon
      
      # Escaneo programado semanal
      (crontab -l 2>/dev/null; echo "0 3 * * 0 clamscan -r /home --log=/var/log/clamav/scan.log") | crontab -
      
      echo "✅ ClamAV configurado"
      echo "  • Base de datos actualizada"
      echo "  • Escaneo semanal programado (Domingo 3 AM)"
      sleep 3
      ;;
    5)
      echo "Configurando Auditd..."
      
      cat >> /etc/audit/rules.d/audit.rules <<'EOF'

# Monitoreo de archivos críticos
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/sudoers -p wa -k sudoers_changes

# Monitoreo de configuración de red
-w /etc/network/ -p wa -k network_changes

# Monitoreo de logs
-w /var/log/auth.log -p wa -k auth_log_changes
EOF
      
      systemctl restart auditd
      
      echo "✅ Auditd configurado para monitorear:"
      echo "  • /etc/passwd, shadow, group"
      echo "  • /etc/sudoers"
      echo "  • Configuración de red"
      echo "  • Logs de autenticación"
      sleep 3
      ;;
    6)
      echo "Aplicando políticas de contraseñas..."
      
      # Longitud mínima
      sed -i 's/^PASS_MIN_LEN.*/PASS_MIN_LEN 12/' /etc/login.defs
      
      # Edad de contraseña
      sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
      sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS 1/' /etc/login.defs
      sed -i 's/^PASS_WARN_AGE.*/PASS_WARN_AGE 7/' /etc/login.defs
      
      # PAM para complejidad
      if ! grep -q "minlen=12" /etc/pam.d/common-password; then
        sed -i '/pam_unix.so/s/$/ minlen=12 remember=5/' /etc/pam.d/common-password
      fi
      
      echo "✅ Políticas de contraseñas aplicadas:"
      echo "  • Longitud mínima: 12 caracteres"
      echo "  • Expiración: 90 días"
      echo "  • Recordar últimas 5 contraseñas"
      sleep 3
      ;;
    7)
      echo "Deshabilitando servicios innecesarios..."
      
      for service in bluetooth cups avahi-daemon; do
        systemctl disable $service 2>/dev/null && echo "  ❌ $service deshabilitado"
        systemctl stop $service 2>/dev/null
      done
      
      echo "✅ Servicios innecesarios deshabilitados"
      sleep 2
      ;;
    8)
      echo "Ejecutando análisis de seguridad con Lynis..."
      echo "Esto puede tardar unos minutos..."
      echo ""
      
      lynis audit system --quick
      
      read -p "Presiona Enter..."
      ;;
    9)
      echo "Escaneando rootkits con rkhunter..."
      
      rkhunter --update
      rkhunter --check --skip-keypress
      
      read -p "Presiona Enter para ver el reporte..."
      cat /var/log/rkhunter.log | tail -50
      read -p "Presiona Enter..."
      ;;
    10)
      exit 0
      ;;
  esac
done
