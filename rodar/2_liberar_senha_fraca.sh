#!/bin/bash

FILE="/etc/pam.d/common-password"
BACKUP="/etc/pam.d/common-password.bak"

# 1. Verifica se o backup já existe (para não sobrescrever o original com uma versão já alterada)
if [ ! -f "$BACKUP" ]; then
    sudo cp "$FILE" "$BACKUP"
    echo "Backup criado em $BACKUP."
else
    echo "Backup já existente. Pulando cópia."
fi

# 2. Verifica se a configuração de 'minlen=1' já está presente no arquivo
if grep -q "minlen=1" "$FILE"; then
    echo "As permissões de senha fraca já parecem estar aplicadas. Nada a fazer."
else
    echo "Aplicando permissões para permitir senhas curtas e sem caracteres especiais..."
    
    # Substitui a linha do pam_pwquality com todas as restrições zeradas
    sudo sed -i 's/password\s*requisite\s*pam_pwquality.so.*/password requisite pam_pwquality.so retry=3 minlen=1 ucredit=0 lcredit=0 dcredit=0 ocredit=0 dictcheck=0 obscure=0 enforce_for_root=0/' "$FILE"
    
    echo "Configuração aplicada com sucesso!"
fi
