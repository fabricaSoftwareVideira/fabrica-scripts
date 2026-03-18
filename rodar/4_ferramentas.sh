#!/bin/bash

# Evita prompts de interface durante a instalação
export DEBIAN_FRONTEND=noninteractive

# 1. Elevação de privilégios silenciosa
if [ "$EUID" -ne 0 ]; then 
  echo "Elevando privilégios..."
  echo "$PASS_SUDO" | sudo -S bash "$0" "$@" > /dev/null 2>&1
  exit $?
fi

echo "--- Iniciando Instalação ---"

# 2. Atualiza a lista de pacotes (usando apt-get para scripts)
# O -qq silencia tudo que não for erro, -y confirma
apt-get update -qq

# 3. Instala o Git
echo "Verificando Git..."
apt-get install -y -qq git

# 4. Instala o VS Code via Snap
# O snap já é silencioso se já estiver instalado, mas podemos garantir
echo "Verificando VS Code via Snap..."
snap install code --classic > /dev/null 2>&1 || echo "VS Code já instalado ou erro no snap."

# 5. Verifica as versões
echo "------------------------------"
git --version
code --version
echo "------------------------------"

echo "Instalação concluída!"