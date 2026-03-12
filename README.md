# Fábrica de Software - Scripts de Gerenciamento

Coleção de scripts Bash para gerenciamento e provisionamento remoto de múltiplas máquinas Linux via SSH. Desenvolvido para uso no laboratório da Fábrica de Software do IFC - Campus Videira.

## Visão Geral

O projeto automatiza tarefas de administração em massa, como atualizações de sistema, criação de usuários, configuração de segurança e instalação de ferramentas, executadas em paralelo em um conjunto de computadores definido em um arquivo JSON.

## Estrutura do Projeto

```
scripts/
├── main.sh                    # Orquestrador principal: executa scripts remotamente em todas as máquinas
├── desligar.sh                # Utilitário: desliga remotamente as máquinas online
├── logs/                      # Arquivos de log de execução (ignorados pelo git)
└── rodar/                     # Scripts copiados e executados remotamente
    ├── 1_atualizar.sh         # Atualização completa do sistema (apt)
    ├── 2_liberar_senha_fraca.sh  # Libera política de senha fraca no PAM
    ├── 3_criar_usuarios.sh    # Cria contas de usuário Linux
    ├── 4_ferramentas.sh       # Instala Git e VS Code
    └── data/
        ├── computadores.json        # Lista de máquinas alvo (IP, usuário, senha)
        ├── computadores.json.sample # Exemplo do arquivo de máquinas
        ├── usuarios.json            # Lista de usuários a criar nas máquinas
        └── usuarios.json.sample     # Exemplo do arquivo de usuários
```

## Pré-requisitos

Instale as dependências necessárias na máquina local (orquestradora):

```bash
sudo apt install jq sshpass openssh-client
```

| Dependência | Finalidade |
|---|---|
| `jq` | Leitura e parsing dos arquivos JSON |
| `sshpass` | Autenticação SSH não-interativa via senha |
| `openssh-client` | Conexão SSH e transferência de arquivos (SCP) |

## Configuração

### 1. Configurar máquinas alvo

Crie o arquivo `rodar/data/computadores.json` com base no exemplo:

```bash
cp rodar/data/computadores.json.sample rodar/data/computadores.json
```

Edite o arquivo com os dados das máquinas do laboratório:

```json
[
  { "usuario": "fabrica", "ip": "172.19.2.113", "senha": "ifcvideira" },
  { "usuario": "fabrica", "ip": "172.19.2.122", "senha": "ifcvideira" }
]
```

### 2. Configurar usuários a criar (opcional)

Crie o arquivo `rodar/data/usuarios.json` com base no exemplo:

```bash
cp rodar/data/usuarios.json.sample rodar/data/usuarios.json
```

Edite com os nomes de usuário desejados:

```json
{ "usuarios": ["aluno1", "aluno2"] }
```

## Como Usar

### Executar scripts remotamente

```bash
./main.sh
```

O script apresenta um menu interativo com os scripts disponíveis em `rodar/`. Selecione um script individual ou a opção para executar todos. O progresso e a saída de cada máquina são salvos em `logs/execucao_<TIMESTAMP>.log`.

### Desligar máquinas remotamente

```bash
./desligar.sh
```

Detecta quais máquinas estão online (via ping), apresenta um menu de seleção e envia o comando de desligamento para a máquina escolhida.

## Scripts Disponíveis

| Script | Descrição |
|---|---|
| `1_atualizar.sh` | Executa `apt update`, `upgrade`, `dist-upgrade` e `autoremove` |
| `2_liberar_senha_fraca.sh` | Ajusta o PAM para permitir senhas curtas/simples (ambiente de laboratório) |
| `3_criar_usuarios.sh` | Cria os usuários definidos em `usuarios.json` com senha padrão `ifcvideira` e força troca no primeiro login |
| `4_ferramentas.sh` | Instala Git via `apt` e VS Code via `snap` |

## Observações

- Os scripts assumem máquinas alvo com Debian/Ubuntu (utilizam `apt` e `snap`).
- As senhas ficam armazenadas em texto puro no `computadores.json` — use apenas em redes internas e de confiança.
- O arquivo `computadores.json` está listado no `.gitignore` para evitar exposição de credenciais no repositório.
- Logs de execução ficam em `logs/` e também são ignorados pelo git.

## Licença

MIT © 2026 - Fabrica de Software - IFC Videira
