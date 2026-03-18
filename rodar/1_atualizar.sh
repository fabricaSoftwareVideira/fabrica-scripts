#!/bin/bash

if [ "$EUID" -ne 0 ]; then 
  echo "Este script detectou que não é root, tentando elevar privilégios..."
  echo "$PASS_SUDO" | sudo -S bash "$0" "$@"
  exit $?
fi

# Garante que o script rode como root
if [[ $EUID -ne 0 ]]; then
   echo "Por favor, execute como sudo."
   exit 1
fi

echo "======= INICIANDO ATUALIZAÇÃO DO SISTEMA ======="

# 1. Atualiza a lista de repositórios
echo "[1/4] Atualizando listas de pacotes (update)..."
apt-get update -y

# 2. Atualiza os pacotes instalados
# O parâmetro DEBIAN_FRONTEND evita prompts de configuração de pacotes
echo "[2/4] Aplicando atualizações de pacotes (upgrade)..."
DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold"

# 3. Atualiza o kernel e dependências de sistema (dist-upgrade)
echo "[3/4] Atualizando dependências de sistema (dist-upgrade)..."
DEBIAN_FRONTEND=noninteractive apt-get dist-upgrade -y

# 4. Limpa pacotes desnecessários
echo "[4/4] Removendo pacotes obsoletos (autoremove)..."
apt-get autoremove -y
apt-get autoclean

echo "======= ATUALIZAÇÃO CONCLUÍDA COM SUCESSO ======="
