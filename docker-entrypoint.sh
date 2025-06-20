#!/bin/bash
set -euo pipefail

# Função para logging
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*"
}

# Executar o entrypoint original do WordPress
if [ "$1" = 'apache2-foreground' ]; then
    log "Iniciando configuração do WordPress Plugin Development Environment..."
    
    # Aguardar o banco de dados estar disponível
    log "Aguardando banco de dados..."
    while ! mysqladmin ping -h"${WORDPRESS_DB_HOST}" -u"${WORDPRESS_DB_USER}" -p"${WORDPRESS_DB_PASSWORD}" --silent 2>/dev/null; do
        log "Aguardando conexão com banco de dados..."
        sleep 2
    done
    log "Banco de dados disponível!"
    
    # Executar o entrypoint original do WordPress
    exec docker-entrypoint.sh "$@"
else
    # Se não for o comando padrão, executar diretamente
    exec "$@"
fi 