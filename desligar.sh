#!/bin/bash

# 1. Caminho para o JSON
DIR_ATUAL="$(cd "$(dirname "$0")" && pwd)"
ARQUIVO_JSON="$DIR_ATUAL/rodar/data/computadores.json"

# Verifica dependências
if [ ! -f "$ARQUIVO_JSON" ]; then
    echo "Erro: Arquivo não encontrado em $ARQUIVO_JSON"
    exit 1
fi

# 2. Identifica o IP local desta máquina para ignorá-lo
# Pega o IP da rota padrão (gateway) para garantir que é o IP da rede correta
IP_LOCAL=$(hostname -I | awk '{print $1}')

echo "Seu IP local é: $IP_LOCAL (será ignorado na lista)"
echo "Varrendo a rede para encontrar máquinas ligadas..."
echo "--------------------------------------------------"

# 3. Filtra apenas as máquinas ONLINE e que NÃO sejam o IP local
ATIVOS_IP=()
ATIVOS_DADOS=()

while read -r linha; do
    IP=$(echo "$linha" | jq -r '.ip')
    
    # Se o IP for o mesmo desta máquina, ignora e pula para o próximo
    if [ "$IP" == "$IP_LOCAL" ]; then
        continue
    fi

    # Ping rápido (1 pacote, 1 segundo de espera)
    if ping -c 1 -W 1 "$IP" > /dev/null 2>&1; then
        echo "[ONLINE] $IP"
        ATIVOS_IP+=("$IP")
        ATIVOS_DADOS+=("$linha")
    fi
done < <(jq -c '.[]' "$ARQUIVO_JSON")

# 4. Verifica se encontrou alguém online
if [ ${#ATIVOS_IP[@]} -eq 0 ]; then
    echo "Nenhuma máquina remota da lista está ligada no momento."
    exit 0
fi

echo "--------------------------------------------------"
echo "Escolha qual computador deseja DESLIGAR:"

# 5. Exibe o menu apenas com os computadores remotos ONLINE
for i in "${!ATIVOS_IP[@]}"; do
    echo "[$i] ${ATIVOS_IP[$i]}"
done

echo "--------------------------------------------------"
read -p "Digite o número (ou pressione Ctrl+C): " ESCOLHA

# 6. Validação e Execução
if [[ -z "${ATIVOS_IP[$ESCOLHA]}" ]]; then
    echo "Opção inválida!"
    exit 1
fi

DADOS="${ATIVOS_DADOS[$ESCOLHA]}"
USUARIO=$(echo "$DADOS" | jq -r '.usuario')
IP=$(echo "$DADOS" | jq -r '.ip')
SENHA=$(echo "$DADOS" | jq -r '.senha')

echo "Enviando comando de desligamento para $IP..."

# Adiciona a chave do host e executa o poweroff
ssh-keyscan -H "$IP" >> ~/.ssh/known_hosts 2>/dev/null
sshpass -p "$SENHA" ssh -o ConnectTimeout=5 "$USUARIO@$IP" "echo '$SENHA' | sudo -S poweroff"

if [ $? -eq 0 ]; then
    echo "Sucesso! $IP está desligando."
else
    echo "Erro ao tentar desligar $IP via SSH."
fi
