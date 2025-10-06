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

# Função para exibir status do servidor
exibir_status() {
    clear
    echo -e "${CIANO}${NEGRITO}====================="
    echo "Monitoramento do Servidor"
    echo "=====================${RESET}"
    echo
    
    # Informações do sistema
    info "=== INFORMAÇÕES DO SISTEMA ==="
    info "Data/Hora: $(date)"
    info "Uptime: $(uptime -p)"
    info "CPU: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | awk -F'%' '{print $1}')% de uso"
    info "Memória: $(free | grep Mem | awk '{printf("%.2f%%", $3/$2 * 100.0)}') de uso"
    info "Espaço em disco: $(df -h . | awk 'NR==2{print $5 " usado"}')"
    echo
    
    # Status do processo do servidor
    info "=== STATUS DO SERVIDOR ==="
    if pgrep -f "java.*server.jar" > /dev/null; then
        mensagem "${VERDE}[ONLINE]${RESET}" "Servidor Minecraft está rodando"
        info "PID do servidor: $(pgrep -f 'java.*server.jar')"
        info "Uso de memória do servidor: $(ps -p $(pgrep -f 'java.*server.jar') -o %mem --no-headers)%"
    else
        mensagem "${VERMELHO}[OFFLINE]${RESET}" "Servidor Minecraft NÃO está rodando"
    fi
    echo
    
    # Informações do mundo
    info "=== INFORMAÇÕES DO MUNDO ==="
    if [ -d "Dev-Junior" ]; then
        info "Tamanho do mundo: $(du -sh Dev-Junior | cut -f1)"
        info "Jogadores online: $(find Dev-Junior/playerdata -name "*.dat" -type f 2>/dev/null | wc -l)"
    else
        info "Mundo não encontrado"
    fi
    echo
    
    # Últimas linhas do log
    info "=== ÚLTIMAS LINHAS DO LOG ==="
    if [ -f "logs/latest.log" ]; then
        tail -n 10 logs/latest.log
    elif [ -f "server.log" ]; then
        tail -n 10 server.log
    else
        info "Nenhum arquivo de log encontrado"
    fi
    echo
    
    info "Pressione Ctrl+C para sair"
}

# Função para monitoramento contínuo
monitorar_continuo() {
    while true; do
        exibir_status
        sleep 5
    done
}

# Função para verificar se o servidor está com lentidão
verificar_lentidao() {
    info "Verificando desempenho do servidor..."
    
    # Checar se o arquivo de log existe
    if [ -f "logs/latest.log" ]; then
        # Procurar por mensagens de lag no log
        LAG_MSG=$(grep -i "can't keep up" logs/latest.log | tail -n 1)
        if [ ! -z "$LAG_MSG" ]; then
            mensagem "${AMARELO}[ATENÇÃO]${RESET}" "Possível lentidão detectada no servidor"
            info "Última mensagem de lag: $LAG_MSG"
        else
            sucesso "Nenhuma mensagem de lentidão detectada recentemente"
        fi
    else
        info "Arquivo de log não encontrado para verificação de lentidão"
    fi
}

# Menu principal
exibir_menu() {
    while true; do
        echo -e "${LILAS}${NEGRITO}Escolha uma opção:${RESET}"
        echo "1) Ver status atual"
        echo "2) Monitoramento contínuo"
        echo "3) Verificar lentidão"
        echo "4) Ver logs completos"
        echo "5) Sair"
        read -p "Opção: " opcao
        
        case $opcao in
            1) clear; exibir_status; read -p "Pressione Enter para continuar..."; clear ;;
            2) monitorar_continuo ;;
            3) verificar_lentidao; read -p "Pressione Enter para continuar..."; clear ;;
            4) 
                if [ -f "logs/latest.log" ]; then
                    less logs/latest.log
                else
                    info "Nenhum log disponível para visualização"
                    read -p "Pressione Enter para continuar..."
                fi
                clear ;;
            5) exit 0 ;;
            *) erro "Opção inválida!" ;;
        esac
    done
}

# Executar função principal baseada no argumento
case "${1}" in
    --status) exibir_status ;;
    --check-lag) verificar_lentidao ;;
    *) exibir_menu ;;
esac