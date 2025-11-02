#!/bin/bash
# Script de resumen del proyecto mejorado

clear

cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════╗
║                                                                      ║
║     🎓  PROYECTO ANSIBLE PROFESIONAL - SISTEMAS OPERATIVOS          ║
║         Laboratorio de Gestión y Seguridad de la Información        ║
║                                                                      ║
╚══════════════════════════════════════════════════════════════════════╝

🎯 CAPACIDAD DESARROLLADA: GESTIÓN DE LA SEGURIDAD DE LA INFORMACIÓN

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📦 COMPONENTES IMPLEMENTADOS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1️⃣  GESTIÓN DE PROCESOS Y SERVICIOS
   ✅ Monitoreo con htop, iotop, nethogs, sysstat
   ✅ Dashboard de servicios en tiempo real
   ✅ Watchdog con auto-reinicio de servicios críticos
   ✅ Límites de recursos configurados

2️⃣  ADMINISTRACIÓN DE USUARIOS Y PERMISOS
   ✅ Políticas de contraseñas seguras (12+ caracteres)
   ✅ Grupos: admins, developers, operators
   ✅ Sudo configurado por grupos
   ✅ Auditoría de accesos SSH
   ✅ Expiración de sesiones (15 min)

3️⃣  AUTOMATIZACIÓN DE TAREAS (CRON)
   ✅ Respaldo automático diario (3 AM)
   ✅ Limpieza del sistema semanal (Domingo 2 AM)
   ✅ Actualizaciones de seguridad (4 AM)
   ✅ Monitoreo de servicios (cada 5 min)
   ✅ 10 tareas automatizadas en total

4️⃣  GESTIÓN DE ALMACENAMIENTO
   ✅ Análisis diario de uso de disco
   ✅ Limpieza inteligente automática (>80%)
   ✅ Respaldos en /backup/
   ✅ Alertas de capacidad
   ✅ Dashboard de almacenamiento

5️⃣  SEGURIDAD DEL ENTORNO
   ✅ Firewall UFW (deny entrada, allow salida)
   ✅ Fail2ban (protección fuerza bruta)
   ✅ ClamAV antivirus (escaneo semanal)
   ✅ Hardening del kernel
   ✅ Auditoría con auditd
   ✅ Herramientas: Lynis, rkhunter, aide

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🖥️  VMs CREADAS EN ESXi
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

EOF

echo "┌────────────────────┬──────┬─────────┬────────┬──────────────┐"
echo "│ VM                 │ CPU  │ RAM     │ Disco  │ Estado       │"
echo "├────────────────────┼──────┼─────────┼────────┼──────────────┤"
echo "│ Windows11-Ansible  │ 3    │ 5 GB    │ 40 GB  │ ✅ Creada    │"
echo "│ Ubuntu-Ansible     │ 2    │ 2 GB    │ 25 GB  │ ✅ Creada    │"
echo "│ pfSense-Ansible    │ 1    │ 2 GB    │ 20 GB  │ ✅ Creada    │"
echo "└────────────────────┴──────┴─────────┴────────┴──────────────┘"

cat << 'EOF'

🔐 Acceso a ESXi: https://168.121.48.254:10104
   Usuario: root
   Password: (en Vault)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📁 ESTRUCTURA DEL PROYECTO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ansible-so/
├── 📂 roles/
│   ├── system_monitoring/      # Gestión de procesos
│   ├── user_management/        # Usuarios y permisos
│   ├── task_automation/        # Automatización con cron
│   ├── storage_management/     # Gestión de almacenamiento
│   ├── security_hardening/     # Seguridad completa
│   └── vm_provisioning/        # Creación de VMs
│
├── 📂 playbooks/
│   ├── create_*_simple.yml     # Crear VMs individuales
│   └── configure_ubuntu_complete.yml  # 🎯 Configuración completa
│
├── 📂 inventory/
│   └── production.ini          # Inventario de hosts
│
└── 📄 Documentación
    ├── PROYECTO_COMPLETO.md    # 📖 Documentación completa
    └── RESUMEN_FINAL.md        # 📋 Este resumen

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🚀 COMANDOS PRINCIPALES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📦 Crear VMs en ESXi:
   ./create_all_vms.sh

🔧 Configurar Ubuntu completo:
   # 1. Instala Ubuntu en la VM desde ESXi
   # 2. Edita inventory/production.ini con la IP
   # 3. Ejecuta:
   ansible-playbook -i inventory/production.ini \
     playbooks/configure_ubuntu_complete.yml

🎮 Centro de Control (después de configurar):
   ssh usuario@ip-ubuntu
   sudo /usr/local/bin/system_control.sh

📊 Dashboards individuales:
   /usr/local/bin/service_dashboard.sh      # Servicios
   /usr/local/bin/user_report.sh            # Usuarios
   /usr/local/bin/cron_dashboard.sh         # Tareas programadas
   /usr/local/bin/storage_dashboard.sh      # Almacenamiento
   /usr/local/bin/security_dashboard.sh     # Seguridad

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📊 TAREAS AUTOMATIZADAS (10 TAREAS)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━��━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⏰ Diario 2:00 AM  → Limpieza del sistema
⏰ Diario 3:00 AM  → Respaldo automático
⏰ Diario 4:00 AM  → Actualizaciones de seguridad
⏰ Diario 1:30 AM  → Análisis de almacenamiento
⏰ Diario 2:00 AM  → Respaldo de configuraciones
⏰ Cada 5 min      → Monitoreo de servicios (watchdog)
⏰ Cada hora       → Monitoreo de procesos
⏰ Cada 6 horas    → Limpieza inteligente
⏰ Semanal (Sáb)   → Escaneo antivirus ClamAV
⏰ Semanal (Dom)   → Auditoría de seguridad Lynis

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🎓 APRENDIZAJES CUBIERTOS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Gestión de procesos (top, ps, systemctl)
✅ Administración de usuarios y permisos
✅ Políticas de contraseñas y grupos
✅ Automatización con cron
✅ Gestión de almacenamiento y respaldos
✅ Configuración de firewall (UFW)
✅ Instalación de antivirus (ClamAV)
✅ Hardening del sistema
✅ Auditoría y logging
✅ Automatización con Ansible
✅ Gestión de secretos con Vault
✅ Infraestructura como código

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📖 DOCUMENTACIÓN
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📄 Documentación completa:   PROYECTO_COMPLETO.md
📄 Resumen ejecutivo:        RESUMEN_FINAL.md
📄 Guía de inicio rápido:    START_HERE.md

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 JUSTIFICACIÓN DEL PROYECTO:

Este laboratorio demuestra la capacidad de GESTIONAR LA SEGURIDAD DE LA
INFORMACIÓN mediante la implementación de controles operativos, políticas
de seguridad, automatización y monitoreo continuo.

La automatización con Ansible garantiza:
  • Configuración consistente y reproducible
  • Reducción de errores humanos
  • Escalabilidad a múltiples servidores
  • Documentación como código
  • Control de versiones de infraestructura

Habilidades aplicables en entornos académicos y profesionales.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📅 Fecha: Octubre 30, 2025
🤖 Automatizado con: Ansible + Docker + HashiCorp Vault
👨‍🎓 Proyecto Académico - Sistemas Operativos

╔══════════════════════════════════════════════════════════════════════╗
║                    ✅ PROYECTO COMPLETADO                            ║
╚══════════════════════════════════════════════════════════════════════╝

EOF
