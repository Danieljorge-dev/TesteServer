#!/bin/bash

# Cores para o terminal
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
AZUL='\033[0;34m'
CIANO='\033[0;36m'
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

info "Iniciando otimização do servidor Minecraft..."

# Verificar se server.properties existe
if [ ! -f "server.properties" ]; then
    erro "Arquivo server.properties não encontrado!"
    exit 1
fi

info "Aplicando otimizações de performance..."

# Otimizações de propriedades do servidor
sed -i 's/^entity-broadcast-range-percentage=.*/entity-broadcast-range-percentage=75/' server.properties
sed -i 's/^simulation-distance=.*/simulation-distance=8/' server.properties
sed -i 's/^view-distance=.*/view-distance=8/' server.properties
sed -i 's/^max-chained-neighbor-updates=.*/max-chained-neighbor-updates=1000000/' server.properties
sed -i 's/^network-compression-threshold=.*/network-compression-threshold=256/' server.properties
sed -i 's/^spawn-protection=.*/spawn-protection=8/' server.properties  # Reduzindo proteção para melhor performance
sed -i 's/^max-world-size=.*/max-world-size=10000/' server.properties  # Limitando tamanho para melhor performance

info "Otimizações aplicadas com sucesso!"
info "Configurações atualizadas:"
info "- entity-broadcast-range-percentage: 75 (melhora performance de rede)"
info "- simulation-distance: 8 (equilíbrio entre performance e jogabilidade)"
info "- view-distance: 8 (equilíbrio entre performance e jogabilidade)"
info "- spawn-protection: 8 (reduzido para melhor performance)"
info "- max-world-size: 10000 (limitado para melhor performance)"

# Verificar se há configurações específicas do Fabric/MODs
if [ -d "config" ]; then
    info "Verificando configurações de MODs..."
    
    # Otimizações para VeinMiner se presente
    if [ -f "config/veinminer.json" ]; then
        info "Otimizando configurações do VeinMiner..."
        # Aqui você pode adicionar otimizações específicas para VeinMiner
    fi
    
    # Otimizações para outros MODs podem ser adicionadas aqui
    info "Verificação de configurações de MODs concluída."
fi

sucesso "Processo de otimização concluído!"
info "Reinicie o servidor para aplicar as alterações."