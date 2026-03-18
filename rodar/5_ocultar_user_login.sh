#!/bin/bash

# Caminho correto do arquivo de configuração do GDM
ARQUIVO="/etc/gdm3/greeter.dconf-defaults"
CONFIG="disable-user-list=true"
SECAO="\[org\/gnome\/login-screen\]"

echo "Configurando GDM em $ARQUIVO para ocultar lista de usuários..."

# 1. Verifica se o arquivo existe
if [ ! -f "$ARQUIVO" ]; then
    echo "Erro: Arquivo $ARQUIVO não encontrado!"
    exit 1
fi

# 2. Garante que a seção [org/gnome/login-screen] existe e não está comentada
# Se não existir, o script adiciona ao final do arquivo
if ! grep -q "^\[org/gnome/login-screen\]" "$ARQUIVO"; then
    echo "$PASS_SUDO" | sudo -S sh -c "echo '' >> $ARQUIVO"
    echo "$PASS_SUDO" | sudo -S sh -c "echo '[org/gnome/login-screen]' >> $ARQUIVO"
fi

# 3. Verifica se a configuração já está lá
if grep -q "disable-user-list" "$ARQUIVO"; then
    # Se já existe, garante que está como 'true' e sem o '#' (descomenta)
    echo "Atualizando configuração existente..."
    echo "$PASS_SUDO" | sudo -S sed -i "s/.*disable-user-list.*/$CONFIG/" "$ARQUIVO"
else
    # Se não existe, insere logo abaixo da seção correspondente
    echo "Inserindo nova configuração..."
    echo "$PASS_SUDO" | sudo -S sed -i "/^$SECAO/a $CONFIG" "$ARQUIVO"
fi

# 4. CRUCIAL: Atualiza o banco de dados do sistema para aplicar a mudança
echo "Compilando schemas e atualizando o sistema..."
echo "$PASS_SUDO" | sudo -S dconf update

echo "-------------------------------------------------------"
echo "Sucesso! A lista de usuários foi desativada no GDM."
echo "A alteração será aplicada no próximo logout ou reinicialização."