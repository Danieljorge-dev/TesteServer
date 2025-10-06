#!/bin/bash

# Cores para o terminal
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
AZUL='\033[0;34m'
CIANO='\033[0;36m'
LILAS='\033[0;35m'
NEGRITO='\033[1m'
RESET='\033[0m'

# Função para exibir mensagem com cor
mensagem() {
    echo -e "${1}${2}${RESET}"
}

# Função para exibir mensagem de erro
erro() {
    mensagem "${VERMELHO}[ERRO]${RESET}" "$1"
}

# Função para exibir mensagem de sucesso
sucesso() {
    mensagem "${VERDE}[SUCESSO]${RESET}" "$1"
}

# Função para exibir mensagem de informação
info() {
    mensagem "${AZUL}[INFO]${RESET}" "$1"
}

info "Iniciando processo de backup..."
DATE=$(date +%F_%H-%M)
BACKUP_FILE="backups/backup-$DATE.tar.gz"

# Criar diretório de backups se não existir
mkdir -p backups

info "Criando backup: $BACKUP_FILE"

# Fazer backup de arquivos importantes (excluindo o mundo ativo para evitar inconsistências)
tar -czf "$BACKUP_FILE" \
    --exclude='Dev-Junior/session.lock' \
    --exclude='Dev-Junior/region' \
    --exclude='Dev-Junior/data' \
    --exclude='logs' \
    --exclude='backups' \
    --exclude='.fabric/processedMods' \
    --exclude='.fabric/remappedJars' \
    --exclude='.fabric/server' \
    --exclude='libraries' \
    --exclude='versions' \
    "$(ls -la | grep '^d' | awk '{print $NF}' | grep -v -E 'logs|backups|libraries|versions')" \
    "*.json" "server.properties" "config/" 2>/dev/null

if [ $? -eq 0 ]; then
    sucesso "Backup criado com sucesso: $BACKUP_FILE"
    info "Tamanho do backup: $(du -h "$BACKUP_FILE" | cut -f1)"
else
    erro "Erro ao criar backup"
    exit 1
fi

# Manter apenas os últimos 5 backups
info "Limpando backups antigos (mantendo os últimos 5)..."
ls -t backups/backup-*.tar.gz 2>/dev/null | tail -n +6 | xargs rm -f 2>/dev/null

sucesso "Processo de backup concluído"