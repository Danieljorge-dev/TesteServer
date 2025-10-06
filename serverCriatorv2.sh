#!/bin/bash

# --- setup_generic_server.sh ---
# Um script configurador universal para qualquer servidor Minecraft .jar.
# Ele assume que o usuário já baixou o arquivo .jar.

# Garante que o script pare se algum comando falhar
set -e

# --- Verificações Iniciais ---
if ! command -v java &> /dev/null; then
    echo "ERRO: Java não foi encontrado no seu PATH."
    exit 1
fi

# --- Lógica Principal do Script ---
echo "================================================="
echo "   Configurador Universal de Servidor Minecraft"
echo "================================================="
echo "Este script irá configurar um servidor a partir de um arquivo .jar que você já baixou."
echo

# 1. Pede o caminho para o arquivo .jar
# O "-e" habilita o auto-completar com a tecla TAB, o que ajuda muito!
read -e -p "Por favor, arraste o arquivo .jar para o terminal ou digite o caminho completo: " JAR_PATH

# Remove aspas simples que podem ser adicionadas ao arrastar e soltar
JAR_PATH=${JAR_PATH//\'/}

# 2. Valida se o arquivo existe
if [ ! -f "$JAR_PATH" ]; then
    echo "ERRO: Arquivo não encontrado no caminho especificado."
    echo "Caminho fornecido: '$JAR_PATH'"
    exit 1
fi

# 3. Pede os outros detalhes
read -p "Digite o nome que você quer dar para a pasta do servidor: " SERVER_NAME
read -p "Digite a quantidade de RAM a ser alocada (ex: 2G, 4G): " RAM_ALLOCATION

# 4. Inicia a configuração
echo "Iniciando a configuração para o servidor '${SERVER_NAME}'..."
mkdir -p "$SERVER_NAME"

# 5. Copia o JAR do usuário para a nova pasta, renomeando para 'server.jar' por padrão
echo "Copiando o arquivo do servidor..."
cp "$JAR_PATH" "${SERVER_NAME}/server.jar"

# 6. Entra na pasta e cria os arquivos de configuração
cd "$SERVER_NAME"

echo "eula=true" > eula.txt

echo "Criando o script de inicialização 'start.sh'..."
cat > start.sh <<EOL
#!/bin/bash
# Script para iniciar o servidor

java -Xms${RAM_ALLOCATION} -Xmx${RAM_ALLOCATION} -jar server.jar nogui
EOL
chmod +x start.sh

echo
echo "================================================="
echo "        Servidor configurado com sucesso!"
echo "================================================="
echo
echo "Para iniciar:"
echo "1. Acesse a pasta do servidor: cd \"${SERVER_NAME}\""
echo "2. Execute o script de início: ./start.sh"
echo
