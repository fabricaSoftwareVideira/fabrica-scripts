#!/bin/bash

# Obtém o diretório onde este script está localizado
DIR_ATUAL="$(cd "$(dirname "$0")" && pwd)"
# Define o caminho para o JSON relativo à pasta do script
ARQUIVO_JSON="$DIR_ATUAL/data/usuarios.json"

# Configurações
SENHA_PADRAO="ifcvideira"

# Verifica se o arquivo JSON existe antes de continuar
if [ ! -f "$ARQUIVO_JSON" ]; then
    echo "Erro: Arquivo $ARQUIVO_JSON não encontrado!"
    exit 1
fi

# Verifica se o jq está instalado (e tenta instalar se não estiver)
if ! command -v jq &> /dev/null; then
    echo "Instalando jq para processar o JSON..."
    apt-get update && apt-get install -y jq
fi

# Verifica se o script roda como root
if [[ $EUID -ne 0 ]]; then
   echo "Por favor, execute como sudo."
   exit 1
fi

echo "Lendo usuários de: $ARQUIVO_JSON"

# Extrai os nomes do JSON e itera sobre eles
# Nota: Ajustei para '.usuarios[]' conforme seu script original
for NOME in $(jq -r '.usuarios[]' "$ARQUIVO_JSON"); do
    
    # Verifica se o usuário já existe no sistema
    if id "$NOME" &>/dev/null; then
        echo "[-] Usuário '$NOME' já existe. Ignorando..."
    else
        # Cria o usuário, define senha e força a troca no 1º login
        useradd -m -s /bin/bash "$NOME"
        echo "$NOME:$SENHA_PADRAO" | chpasswd
        chage -d 0 "$NOME"
        
        echo "[+] Usuário '$NOME' criado com sucesso!"
    fi
done
