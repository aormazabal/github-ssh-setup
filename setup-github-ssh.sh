#!/bin/bash

# Script para configurar clave SSH para GitHub
# Genera y configura automáticamente una clave SSH para usar con GitHub

set -e  # Salir si hay algún error

echo "=== Configuración de clave SSH para GitHub ==="
echo

# Solicitar email si no se proporciona como argumento
if [ -z "$1" ]; then
    read -p "Ingresa tu email de GitHub: " EMAIL
else
    EMAIL="$1"
fi

echo "Usando email: $EMAIL"
echo

# Crear directorio ssh si no existe y navegar a él
echo "1. Creando directorio ~/.ssh si no existe..."
mkdir -p ~/.ssh
cd ~/.ssh

# Generar clave SSH
echo "2. Generando clave SSH..."
echo
ssh-keygen -t ed25519 -C "$EMAIL" -f "$HOME/.ssh/id_github" -N ""

# Verificar que se creó la clave
if [ ! -f "id_github" ] || [ ! -f "id_github.pub" ]; then
    echo "Error: No se encontraron los archivos de clave SSH."
    echo "Asegúrate de haber nombrado la clave como 'id_github'"
    exit 1
fi

# Iniciar ssh-agent y agregar la clave
echo
echo "3. Iniciando ssh-agent y agregando la clave..."
eval "$(ssh-agent -s)"
ssh-add id_github

# Mostrar la clave pública
echo
echo "4. Tu clave pública SSH:"
echo "================================================"
cat id_github.pub
echo "================================================"
echo

# Crear configuración SSH para GitHub
echo "5. Configurando SSH para GitHub..."
CONFIG_ENTRY="Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_github"

# Verificar si ya existe la configuración
if [ -f "config" ] && grep -q "github.com" config; then
    echo "La configuración para github.com ya existe en ~/.ssh/config"
else
    echo "$CONFIG_ENTRY" >> config
    echo "Configuración SSH agregada a ~/.ssh/config"
fi

# Establecer permisos correctos
chmod 600 id_github
chmod 644 id_github.pub
chmod 644 config

echo
echo "=== Configuración completada ==="
echo
echo "PRÓXIMOS PASOS:"
echo "1. Copia la clave pública mostrada arriba"
echo "2. Ve a https://github.com/settings/keys"
echo "3. Haz clic en 'New SSH key'"
echo "4. Pega la clave en el campo 'Key'"
echo "5. Dale un título descriptivo"
echo "6. Haz clic en 'Add SSH key'"
echo
echo "Para probar la conexión después de agregar la clave:"
echo "ssh -T git@github.com"
echo
