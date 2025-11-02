#!/bin/bash
# Script de Gestión de Usuarios - CREAR y MODIFICAR

if [ "$EUID" -ne 0 ]; then 
  echo "❌ Este script debe ejecutarse como root (sudo)"
  exit 1
fi

while true; do
  clear
  cat << 'MENU'
╔════════════════════════════════════════════════╗
║     👥 GESTIÓN DE USUARIOS                    ║
╚════════════════════════════════════════════════╝

1. ➕ Crear nuevo usuario
2. ➕ Crear nuevo grupo
3. 👤 Añadir usuario a grupo
4. 🔑 Cambiar contraseña de usuario
5. 🛡️  Dar permisos sudo a usuario
6. ❌ Eliminar usuario
7. ❌ Eliminar grupo
8. 🔒 Bloquear usuario
9. 🔓 Desbloquear usuario
10. 📋 Listar usuarios
11. 📋 Listar grupos
12. 🚪 Volver

MENU
  read -p "Opción [1-12]: " opt
  
  case $opt in
    1)
      read -p "Nombre del usuario: " username
      read -p "¿Crear directorio home? (s/n): " create_home
      
      if [ "$create_home" = "s" ]; then
        useradd -m -s /bin/bash "$username"
      else
        useradd -s /bin/bash "$username"
      fi
      
      passwd "$username"
      echo "✅ Usuario $username creado"
      sleep 2
      ;;
    2)
      read -p "Nombre del grupo: " groupname
      groupadd "$groupname"
      echo "✅ Grupo $groupname creado"
      sleep 2
      ;;
    3)
      read -p "Usuario: " username
      read -p "Grupo: " groupname
      usermod -aG "$groupname" "$username"
      echo "✅ Usuario $username añadido al grupo $groupname"
      sleep 2
      ;;
    4)
      read -p "Usuario: " username
      passwd "$username"
      ;;
    5)
      read -p "Usuario: " username
      usermod -aG sudo "$username"
      echo "✅ Usuario $username añadido al grupo sudo"
      echo "Ahora puede ejecutar comandos con sudo"
      sleep 3
      ;;
    6)
      read -p "Usuario a eliminar: " username
      read -p "¿Eliminar también su directorio home? (s/n): " del_home
      
      if [ "$del_home" = "s" ]; then
        userdel -r "$username"
      else
        userdel "$username"
      fi
      echo "✅ Usuario $username eliminado"
      sleep 2
      ;;
    7)
      read -p "Grupo a eliminar: " groupname
      groupdel "$groupname"
      echo "✅ Grupo $groupname eliminado"
      sleep 2
      ;;
    8)
      read -p "Usuario a bloquear: " username
      passwd -l "$username"
      echo "🔒 Usuario $username bloqueado"
      sleep 2
      ;;
    9)
      read -p "Usuario a desbloquear: " username
      passwd -u "$username"
      echo "🔓 Usuario $username desbloqueado"
      sleep 2
      ;;
    10)
      echo "═══ USUARIOS DEL SISTEMA ═══"
      cut -d: -f1,3,6 /etc/passwd | column -t -s:
      read -p "Presiona Enter..."
      ;;
    11)
      echo "═══ GRUPOS DEL SISTEMA ═══"
      cut -d: -f1,3 /etc/group | column -t -s:
      read -p "Presiona Enter..."
      ;;
    12)
      exit 0
      ;;
  esac
done
