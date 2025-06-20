#!/bin/bash

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para logging colorido
log() {
    echo -e "${GREEN}[DEV-TOOLS]${NC} $*"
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

# Função para mostrar ajuda
show_help() {
    echo "Ferramentas de Desenvolvimento WordPress Plugin"
    echo ""
    echo "Uso: $0 [comando] [opções]"
    echo ""
    echo "Comandos disponíveis:"
    echo "  install-plugin [nome]    - Instalar plugin do repositório WordPress"
    echo "  activate-plugin [nome]   - Ativar plugin"
    echo "  deactivate-plugin [nome] - Desativar plugin"
    echo "  list-plugins            - Listar todos os plugins"
    echo "  create-plugin [nome]    - Criar estrutura básica de plugin"
    echo "  wp-config               - Mostrar configurações do WordPress"
    echo "  debug-logs              - Mostrar logs de debug do WordPress"
    echo "  clear-cache             - Limpar cache do WordPress"
    echo "  db-backup               - Fazer backup do banco de dados"
    echo "  db-restore [arquivo]    - Restaurar backup do banco de dados"
    echo "  fix-permissions         - Corrigir permissões de arquivos"
    echo "  phpinfo                 - Mostrar informações do PHP"
    echo "  help                    - Mostrar esta ajuda"
    echo ""
}

# Função para instalar plugin
install_plugin() {
    if [ -z "$1" ]; then
        error "Nome do plugin é obrigatório"
        return 1
    fi
    
    log "Instalando plugin: $1"
    wp plugin install "$1" --allow-root
}

# Função para ativar plugin
activate_plugin() {
    if [ -z "$1" ]; then
        error "Nome do plugin é obrigatório"
        return 1
    fi
    
    log "Ativando plugin: $1"
    wp plugin activate "$1" --allow-root
}

# Função para desativar plugin
deactivate_plugin() {
    if [ -z "$1" ]; then
        error "Nome do plugin é obrigatório"
        return 1
    fi
    
    log "Desativando plugin: $1"
    wp plugin deactivate "$1" --allow-root
}

# Função para listar plugins
list_plugins() {
    log "Listando plugins instalados:"
    wp plugin list --allow-root --format=table
}

# Função para criar estrutura básica de plugin
create_plugin() {
    if [ -z "$1" ]; then
        error "Nome do plugin é obrigatório"
        return 1
    fi
    
    local plugin_name="$1"
    local plugin_slug=$(echo "$plugin_name" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
    local plugin_dir="/var/www/html/wp-content/plugins/$plugin_slug"
    
    if [ -d "$plugin_dir" ]; then
        warn "Plugin $plugin_slug já existe!"
        return 1
    fi
    
    log "Criando plugin: $plugin_name"
    
    mkdir -p "$plugin_dir"
    
    # Criar arquivo principal do plugin
    cat > "$plugin_dir/$plugin_slug.php" << EOF
<?php
/**
 * Plugin Name: $plugin_name
 * Plugin URI: https://example.com
 * Description: Descrição do plugin $plugin_name
 * Version: 1.0.0
 * Author: Seu Nome
 * License: GPL v2 or later
 * Text Domain: $plugin_slug
 * Domain Path: /languages
 * Requires PHP: 8.0
 * Requires at least: 5.0
 */

// Prevenir acesso direto
if (!defined('ABSPATH')) {
    exit;
}

// Definir constantes do plugin
define('${plugin_slug^^}_VERSION', '1.0.0');
define('${plugin_slug^^}_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('${plugin_slug^^}_PLUGIN_URL', plugin_dir_url(__FILE__));

/**
 * Ativar plugin
 */
function ${plugin_slug}_activate() {
    // Código de ativação aqui
}
register_activation_hook(__FILE__, '${plugin_slug}_activate');

/**
 * Desativar plugin
 */
function ${plugin_slug}_deactivate() {
    // Código de desativação aqui
}
register_deactivation_hook(__FILE__, '${plugin_slug}_deactivate');

/**
 * Inicializar plugin
 */
function ${plugin_slug}_init() {
    // Código de inicialização aqui
    load_plugin_textdomain('$plugin_slug', false, dirname(plugin_basename(__FILE__)) . '/languages');
}
add_action('plugins_loaded', '${plugin_slug}_init');

/**
 * Enqueue scripts e styles
 */
function ${plugin_slug}_enqueue_scripts() {
    wp_enqueue_style('$plugin_slug-style', ${plugin_slug^^}_PLUGIN_URL . 'assets/css/style.css', [], ${plugin_slug^^}_VERSION);
    wp_enqueue_script('$plugin_slug-script', ${plugin_slug^^}_PLUGIN_URL . 'assets/js/script.js', ['jquery'], ${plugin_slug^^}_VERSION, true);
}
add_action('wp_enqueue_scripts', '${plugin_slug}_enqueue_scripts');
EOF

    # Criar estrutura de diretórios
    mkdir -p "$plugin_dir/assets/css"
    mkdir -p "$plugin_dir/assets/js"
    mkdir -p "$plugin_dir/includes"
    mkdir -p "$plugin_dir/admin"
    mkdir -p "$plugin_dir/languages"
    
    # Criar arquivo CSS básico
    cat > "$plugin_dir/assets/css/style.css" << EOF
/* CSS do Plugin $plugin_name */
.$plugin_slug {
    /* Seus estilos aqui */
}
EOF

    # Criar arquivo JS básico
    cat > "$plugin_dir/assets/js/script.js" << EOF
// JavaScript do Plugin $plugin_name
jQuery(document).ready(function(\$) {
    // Seu código JavaScript aqui
});
EOF

    # Criar README
    cat > "$plugin_dir/README.md" << EOF
# $plugin_name

Descrição do plugin $plugin_name.

## Instalação

1. Faça upload do plugin para \`/wp-content/plugins/$plugin_slug/\`
2. Ative o plugin através do menu 'Plugins' no WordPress

## Uso

Instruções de uso do plugin.

## Changelog

### 1.0.0
- Versão inicial
EOF

    chown -R www-data:www-data "$plugin_dir"
    chmod -R 755 "$plugin_dir"
    
    log "Plugin $plugin_name criado com sucesso em: $plugin_dir"
    info "Para ativar o plugin, execute: wp plugin activate $plugin_slug --allow-root"
}

# Função para mostrar configurações do WordPress
show_wp_config() {
    log "Configurações do WordPress:"
    wp config list --allow-root --format=table
}

# Função para mostrar logs de debug
show_debug_logs() {
    local debug_log="/var/www/html/wp-content/debug.log"
    
    if [ -f "$debug_log" ]; then
        log "Últimas 50 linhas do debug.log:"
        tail -n 50 "$debug_log"
    else
        warn "Arquivo debug.log não encontrado"
    fi
    
    # Também mostrar logs do PHP se existirem
    if [ -f "/var/log/php_errors.log" ]; then
        log "Últimas 20 linhas dos erros PHP:"
        tail -n 20 /var/log/php_errors.log
    fi
}

# Função para limpar cache
clear_cache() {
    log "Limpando caches..."
    
    # Cache do WordPress
    wp cache flush --allow-root
    
    # Cache de objeto se existir
    if [ -d "/var/www/html/wp-content/cache" ]; then
        rm -rf /var/www/html/wp-content/cache/*
        log "Cache de objeto limpo"
    fi
    
    # Rewrite rules
    wp rewrite flush --allow-root
    
    log "Cache limpo com sucesso!"
}

# Função para backup do banco
db_backup() {
    local backup_dir="/var/www/html/wp-content/backups"
    local backup_file="$backup_dir/backup-$(date +%Y%m%d-%H%M%S).sql"
    
    mkdir -p "$backup_dir"
    
    log "Fazendo backup do banco de dados..."
    wp db export "$backup_file" --allow-root
    
    log "Backup salvo em: $backup_file"
}

# Função para restaurar backup do banco
db_restore() {
    if [ -z "$1" ]; then
        error "Arquivo de backup é obrigatório"
        return 1
    fi
    
    if [ ! -f "$1" ]; then
        error "Arquivo de backup não encontrado: $1"
        return 1
    fi
    
    warn "ATENÇÃO: Esta operação irá sobrescrever o banco de dados atual!"
    read -p "Tem certeza? (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        log "Restaurando backup do banco de dados..."
        wp db import "$1" --allow-root
        log "Backup restaurado com sucesso!"
    else
        info "Operação cancelada"
    fi
}

# Função para corrigir permissões
fix_permissions() {
    log "Corrigindo permissões de arquivos..."
    
    chown -R www-data:www-data /var/www/html/wp-content
    find /var/www/html/wp-content -type d -exec chmod 755 {} \;
    find /var/www/html/wp-content -type f -exec chmod 644 {} \;
    
    log "Permissões corrigidas!"
}

# Função para mostrar phpinfo
show_phpinfo() {
    log "Informações do PHP:"
    php -i | head -n 50
}

# Script principal
case "${1:-help}" in
    "install-plugin")
        install_plugin "$2"
        ;;
    "activate-plugin")
        activate_plugin "$2"
        ;;
    "deactivate-plugin")
        deactivate_plugin "$2"
        ;;
    "list-plugins")
        list_plugins
        ;;
    "create-plugin")
        create_plugin "$2"
        ;;
    "wp-config")
        show_wp_config
        ;;
    "debug-logs")
        show_debug_logs
        ;;
    "clear-cache")
        clear_cache
        ;;
    "db-backup")
        db_backup
        ;;
    "db-restore")
        db_restore "$2"
        ;;
    "fix-permissions")
        fix_permissions
        ;;
    "phpinfo")
        show_phpinfo
        ;;
    "help"|*)
        show_help
        ;;
esac 