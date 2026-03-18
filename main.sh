#!/bin/bash

# Configurações
PASTA_LOGS="logs"
JSON_FILE="rodar/data/computadores.json"
PASTA_SCRIPTS="rodar"

# Cria a pasta de logs se ela não existir
mkdir -p "$PASTA_LOGS"

# Define o caminho do log dentro da pasta 'logs'
LOG_FILE="$PASTA_LOGS/execucao_$(date +%Y%m%d_%H%M%S).log"

# Função para escrever no log
logar() {
    # Mostra no terminal e anexa ao arquivo de log
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Verifica dependências e pastas
if [ ! -d "$PASTA_SCRIPTS" ]; then 
    echo "Erro: Pasta $PASTA_SCRIPTS não encontrada!"
    exit 1
fi

# Lista scripts disponíveis
scripts=($(ls "$PASTA_SCRIPTS"/*.sh))
echo "------------------------------------------"
for i in "${!scripts[@]}"; do 
    echo "$((i+1))) $(basename "${scripts[$i]}")"
done
echo "$(( ${#scripts[@]} + 1 ))) Rodar TODOS os scripts"
echo "------------------------------------------"
read -p "Escolha uma opção: " escolha

if [ "$escolha" -le "${#scripts[@]}" ]; then
    ALVO_SCRIPT=$(basename "${scripts[$((escolha-1))]}")
    MODO="UNICO"
else
    ALVO_SCRIPT="Todos"
    MODO="TODOS"
fi

logar "Iniciando processo no modo: $MODO ($ALVO_SCRIPT)"

# --- EXECUÇÃO NOS SERVIDORES ---
jq -c '.[]' "$JSON_FILE" | while read -r servidor; do
    USER=$(echo "$servidor" | jq -r '.usuario')
    IP=$(echo "$servidor" | jq -r '.ip')
    PASS=$(echo "$servidor" | jq -r '.senha')

    logar "Tentando conectar em: $USER@$IP"

    # 1. Copia arquivos (Verifica erro no SCP)
    if sshpass -p "$PASS" scp -r -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$PASTA_SCRIPTS" "$USER@$IP:/tmp/scripts_temp" &>/dev/null; then
        
        logar "Arquivos copiados com sucesso para $IP. Iniciando execução remota..."

        # 2. Execução remota - REMOVIDO o -t e ADICIONADO o -q
        # Usamos 'ssh -q' para silenciar banners de login
        sshpass -p "$PASS" ssh -q -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$USER@$IP" << EOF &>> "$LOG_FILE"
            # Cria um arquivo silencioso para evitar banners do Ubuntu no login
            touch ~/.hushlogin
            
            export PASS_SUDO="$PASS"
            chmod +x /tmp/scripts_temp/*.sh
            
            # Entra na pasta e executa
            cd /tmp/scripts_temp || exit
            
            if [ "$MODO" == "UNICO" ]; then
                # Rodando o script específico
                bash "./$ALVO_SCRIPT"
            else
                # Rodando todos, exceto o próprio se houver duplicidade
                for script in *.sh; do
                    bash "./\$script"
                done
            fi
            
            # Limpeza
            rm -rf /tmp/scripts_temp
            rm -f ~/.hushlogin
EOF
        # Verifica se o SSH retornou sucesso (código 0)
        if [ $? -eq 0 ]; then
            logar "SUCESSO: Scripts executados em $IP"
        else
            logar "ERRO: Falha durante a execução dos scripts em $IP (verifique detalhes no log)"
        fi
    else
        logar "ERRO CRÍTICO: Não foi possível copiar arquivos para $IP (Host offline ou senha incorreta)"
    fi
done

logar "Processo finalizado. O log detalhado está em: $LOG_FILE"
