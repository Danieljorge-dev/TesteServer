#!/bin/bash

# --- setup_vanilla_scraper.sh ---
# Um script que baixa o servidor Vanilla "raspando" o link do mcversions.net
# AVISO: Este método é frágil e pode quebrar facilmente.

# Garante que o script pare se algum comando falhar
set -e

# --- Verificações Iniciais ---
if ! command -v java &> /dev/null || ! command -v curl &> /dev/null || ! command -v grep &> /dev/null; then
    echo "ERRO: 'java', 'curl' e 'grep' são necessários."
    exit 1
fi

# --- Função de Scraping ---
get_vanilla_url_from_scraper() {
    local mc_version=$1
    echo "Buscando o link de download para a versão $mc_version em mcversions.net..."

    # 1. Monta a URL da página de download da versão específica
    local page_url="https://mcversions.net/download/${mc_version}"

    # 2. Baixa o conteúdo HTML da página e procura pelo link do "server.jar"
    # Esta é a parte frágil. Procuramos por um link que contenha "server.jar"
    local download_url=$(curl -sSL "$page_url" | grep -o 'https://launcher.mojang.com/v1/objects/[a-zA-Z0-9]*/server.jar' | head -n 1)

    if [ -z "$download_url" ]; then
        echo "ERRO: Não foi possível encontrar o link de download na página."
        echo "O site pode ter mudado de layout ou a versão não existe."
        exit 1
    fi

    echo "$download_url"
}

# --- Lógica Principal do Script ---
echo "================================================="
echo "   Assistente de Servidor Vanilla (via Scraper)"
echo "================================================="
echo

read -p "Digite a versão do Minecraft que você quer baixar (ex: 1.21): " MC_VERSION
read -p "Digite a quantidade de RAM a ser alocada (ex: 2G): " RAM_ALLOCATION

SERVER_NAME="vanilla-server-${MC_VERSION}"
echo "Criando o servidor na pasta: $SERVER_NAME"
mkdir -p "$SERVER_NAME"
cd "$SERVER_NAME"

# Chama a função de scraping para obter a URL
DOWNLOAD_URL=$(get_vanilla_url_from_scraper "$MC_VERSION")

echo "Link encontrado: $DOWNLOAD_URL"
echo "Baixando server.jar..."
curl -o server.jar "$DOWNLOAD_URL"
echo "Download concluído!"

echo "eula=true" > eula.txt

echo "Criando script de inicialização 'start.sh'..."
cat > start.sh <<EOL
#!/bin/bash
java -Xms${RAM_ALLOCATION} -Xmx${RAM_ALLOCATION} -jar server.jar nogui
EOL
chmod +x start.sh

echo
echo "Configuração concluída!"
echo "Para iniciar, acesse a pasta 'cd ${SERVER_NAME}' e execute './start.sh'"
echo
