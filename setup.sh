#!/bin/bash
set -euo pipefail

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para logging colorido
log() {
    echo -e "${GREEN}[SETUP]${NC} $*"
}

error() {
    echo -e "${RED}[ERROR]${NC} $*"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

log "Iniciando configuração do ambiente de desenvolvimento WordPress..."

# Aguardar o banco de dados estar disponível
log "Aguardando banco de dados estar disponível..."
timeout=120
while ! mysqladmin ping -h"$WORDPRESS_DB_HOST" -u"$WORDPRESS_DB_USER" -p"$WORDPRESS_DB_PASSWORD" --silent 2>/dev/null; do
    if [ $timeout -le 0 ]; then
        error "Timeout aguardando banco de dados"
        exit 1
    fi
    sleep 2
    ((timeout-=2))
done
log "Banco de dados está disponível!"

# Aguardar o WordPress estar disponível
log "Aguardando WordPress estar disponível..."
timeout=60
while ! curl -s http://localhost > /dev/null 2>&1; do
    if [ $timeout -le 0 ]; then
        error "Timeout aguardando WordPress"
        exit 1
    fi
    sleep 1
    ((timeout--))
done

# Verificar se WordPress está instalado
if ! wp core is-installed --allow-root 2>/dev/null; then
    log "WordPress não está instalado. Instalando..."
    
    # Configurar WordPress
    wp core install \
        --url="http://localhost" \
        --title="WordPress Plugin Development" \
        --admin_user="admin" \
        --admin_password="admin" \
        --admin_email="admin@example.com" \
        --allow-root
    
    log "WordPress instalado com sucesso!"
    info "Usuário admin: admin"
    info "Senha admin: admin"
else
    log "WordPress já está instalado"
fi

# Ativar modo de desenvolvimento
wp config set WP_DEBUG true --raw --allow-root
wp config set WP_DEBUG_LOG true --raw --allow-root
wp config set WP_DEBUG_DISPLAY false --raw --allow-root
wp config set SCRIPT_DEBUG true --raw --allow-root

# Configurar permissões
log "Configurando permissões..."
chown -R www-data:www-data /var/www/html/wp-content
chmod -R 755 /var/www/html/wp-content

# Verificar plugins existentes
log "Verificando plugins existentes..."
if wp plugin list --allow-root --format=count > /dev/null 2>&1; then
    plugin_count=$(wp plugin list --allow-root --format=count)
    log "Encontrados ${plugin_count} plugins"
    
    # Listar plugins
    wp plugin list --allow-root --format=table
else
    warn "Nenhum plugin encontrado"
fi

# Instalar tema de desenvolvimento se não existir
if ! wp theme is-installed twentytwentyfour --allow-root; then
    log "Instalando tema twentytwentyfour..."
    wp theme install twentytwentyfour --activate --allow-root
else
    log "Tema twentytwentyfour já está instalado"
fi

# Criar usuário de desenvolvimento adicional
if ! wp user get developer --allow-root > /dev/null 2>&1; then
    log "Criando usuário de desenvolvimento..."
    wp user create developer developer@example.com \
        --role=administrator \
        --user_pass=developer \
        --allow-root
    
    info "Usuário developer criado com senha: developer"
else
    log "Usuário developer já existe"
fi

# Instalar e ativar plugin Query Monitor para debug
if ! wp plugin is-installed query-monitor --allow-root; then
    log "Instalando plugin Query Monitor..."
    wp plugin install query-monitor --activate --allow-root
else
    log "Plugin Query Monitor já está instalado"
fi

# Configurar links permanentes
log "Configurando links permanentes..."
wp rewrite structure '/%postname%/' --allow-root
wp rewrite flush --allow-root

# Criar diretório de cache se não existir
if [ ! -d "/var/www/html/wp-content/cache" ]; then
    log "Criando diretório de cache..."
    mkdir -p /var/www/html/wp-content/cache
    chown -R www-data:www-data /var/www/html/wp-content/cache
fi

# Configurar logs
log "Configurando logs de debug..."
mkdir -p /var/www/html/wp-content/debug
touch /var/www/html/wp-content/debug.log
chown -R www-data:www-data /var/www/html/wp-content/debug.log

# Informações finais
log "Configuração concluída!"
echo ""
info "=================== INFORMAÇÕES DO AMBIENTE ==================="
info "WordPress URL: http://localhost"
info "Admin User: admin / admin"
info "Developer User: developer / developer"
info "PHPMyAdmin: http://localhost:8080"
info "MailHog: http://localhost:8025"
echo ""
info "Plugins disponíveis:"
wp plugin list --allow-root --format=table

echo ""
info "Para acessar o container:"
info "docker exec -it wp-plugin-dev bash"
echo ""
info "Para usar WP-CLI:"
info "wp --allow-root [comando]"
echo ""
log "Ambiente pronto para desenvolvimento de plugins!" 