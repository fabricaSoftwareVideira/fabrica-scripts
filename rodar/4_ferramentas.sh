#!/bin/bash

echo "Iniciando a instalação das ferramentas..."

# 1. Atualiza a lista de pacotes
sudo apt update

# 2. Instala o Git via repositório oficial
echo "Instalando o Git..."
sudo apt install git -y

# 3. Instala o VS Code via Snap (modo clássico para ter acesso ao sistema)
echo "Instalando o VS Code via Snap..."
sudo snap install code --classic

# 4. Verifica as versões instaladas
echo "------------------------------"
git --version
code --version
echo "------------------------------"

echo "Instalação concluída com sucesso!"
