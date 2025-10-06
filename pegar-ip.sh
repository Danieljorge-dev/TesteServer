#!/bin/bash

# --- pegar_ips_dinamico.sh ---
# Versão dinâmica que lê as portas dos arquivos de configuração.

echo "Buscando os IPs e Portas do servidor..."

# --- BUSCA OS IPs ---
IP_INTERNET=$(grep "Domain assigned:" logs/latest.log | tail -n 1 | awk -F'Domain assigned: ' '{print $2}')
IP_LOCAL=$(hostname -I | awk '{print $1}')

# --- BUSCA AS PORTAS DINAMICAMENTE ---
PORTA_JAVA="NÃO ENCONTRADA"
PORTA_BEDROCK="NÃO ENCONTRADA"

# Busca a porta Java no server.properties
if [ -f "server.properties" ]; then
    # Usa 'grep' para achar a linha e 'cut' para pegar o valor depois do '='
    PORTA_JAVA=$(grep "server-port" server.properties | cut -d'=' -f2)
else
    PORTA_JAVA="25565 (padrão)"
fi

# Busca a porta Bedrock no config do Geyser
GEYSER_CONFIG_PATH="config/geyser-fabric.yml"
if [ -f "$GEYSER_CONFIG_PATH" ]; then
    # Usa 'grep' para achar a linha da porta e 'awk' para pegar o último campo (o número)
    PORTA_BEDROCK=$(grep -E "^\s*port:" "$GEYSER_CONFIG_PATH" | head -n 1 | awk '{print $NF}')
else
    PORTA_BEDROCK="19132 (padrão)"
fi


# --- EXIBE OS RESULTADOS ---

# Mostra o IP da internet se ele for encontrado
if [ ! -z "$IP_INTERNET" ]; then
    echo
    echo "============================================="
    echo " ✅ IP para AMIGOS (Internet / Java):"
    echo
    echo " ${IP_INTERNET}"
    echo "============================================="
fi

# Mostra o IP local
if [ ! -z "$IP_LOCAL" ]; then
    echo
    echo "============================================="
    echo " 🏠 IP para JOGAR NA MESMA REDE (LAN):"
    echo
    echo " Java (Endereço): ${IP_LOCAL}"
    echo " Java (Porta)   : ${PORTA_JAVA}"
    echo
    echo " Bedrock (Endereço): ${IP_LOCAL}"
    echo " Bedrock (Porta)   : ${PORTA_BEDROCK}"
    echo "============================================="
fi

if [ -z "$IP_INTERNET" ] && [ -z "$IP_LOCAL" ]; then
    echo "Ainda não encontrei os IPs. Verifique se o servidor já iniciou completamente."
fi
