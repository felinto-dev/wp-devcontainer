# Ambiente de Desenvolvimento WordPress Plugin

Este ambiente DevContainer fornece um setup completo para desenvolvimento de plugins WordPress usando Docker.

## 🚀 Recursos

- **WordPress 6.4** com PHP 8.3 e Apache
- **MariaDB 11.4** para banco de dados
- **PHPMyAdmin** para administração do banco
- **MailHog** para captura de emails
- **WP-CLI** para automação WordPress
- **Composer** para gerenciamento de dependências PHP
- **Node.js & NPM** para ferramentas de build
- **Query Monitor** plugin para debug
- **Ferramentas de desenvolvimento personalizadas**

## 📋 Pré-requisitos

- Docker Desktop instalado
- Visual Studio Code com extensão Dev Containers

## 🔧 Como Usar

### 1. Abrindo o Ambiente

1. Abra o VS Code na pasta raiz do projeto
2. Pressione `Ctrl/Cmd + Shift + P` e digite "Dev Containers: Reopen in Container"
3. Aguarde o ambiente ser construído (primeira execução pode demorar alguns minutos)

### 2. Acessando os Serviços

| Serviço | URL | Credenciais |
|---------|-----|-------------|
| WordPress | http://localhost | admin / admin |
| PHPMyAdmin | http://localhost:8080 | wordpress / wordpress_password |
| MailHog | http://localhost:8025 | - |

### 3. Usuários Padrão

- **Admin**: `admin` / `admin`
- **Developer**: `developer` / `developer`

## 🛠️ Ferramentas de Desenvolvimento

O ambiente inclui um script `dev-tools.sh` com comandos úteis:

```bash
# Dentro do container
bash .devcontainer/dev-tools.sh [comando]
```

### Comandos Disponíveis:

| Comando | Descrição |
|---------|-----------|
| `list-plugins` | Listar todos os plugins |
| `activate-plugin [nome]` | Ativar plugin |
| `deactivate-plugin [nome]` | Desativar plugin |
| `create-plugin [nome]` | Criar estrutura básica de plugin |
| `debug-logs` | Mostrar logs de debug |
| `clear-cache` | Limpar cache do WordPress |
| `db-backup` | Fazer backup do banco |
| `fix-permissions` | Corrigir permissões |
| `wp-config` | Mostrar configurações |

### Exemplos de Uso:

```bash
# Criar novo plugin
bash .devcontainer/dev-tools.sh create-plugin "Meu Novo Plugin"

# Listar plugins
bash .devcontainer/dev-tools.sh list-plugins

# Ver logs de debug
bash .devcontainer/dev-tools.sh debug-logs

# Fazer backup do banco
bash .devcontainer/dev-tools.sh db-backup
```

## 🎯 Desenvolvimento de Plugins

### Estrutura Recomendada

```
wp-content/plugins/meu-plugin/
├── meu-plugin.php          # Arquivo principal
├── includes/               # Classes e funções
├── admin/                  # Interface administrativa
├── assets/
│   ├── css/               # Estilos
│   └── js/                # JavaScript
├── languages/             # Traduções
└── README.md              # Documentação
```

### Comandos WP-CLI Úteis

```bash
# Listar plugins
wp plugin list --allow-root

# Ativar plugin
wp plugin activate nome-do-plugin --allow-root

# Verificar configurações
wp config list --allow-root

# Limpar cache
wp cache flush --allow-root

# Criar usuário
wp user create nome email@example.com --role=administrator --allow-root
```

## 🔧 Configurações de Debug

O ambiente está configurado com debug habilitado:

- `WP_DEBUG = true`
- `WP_DEBUG_LOG = true` 
- `WP_DEBUG_DISPLAY = false`
- `SCRIPT_DEBUG = true`

Logs são salvos em:
- WordPress: `/var/www/html/wp-content/debug.log`
- PHP: `/var/log/php_errors.log`
- Apache: `/var/log/apache2/error.log`

## 📁 Volumes e Persistência

Os dados são persistidos através de volumes Docker:

- `wp-plugin-dev-data`: Arquivos WordPress
- `db-plugin-data`: Banco de dados
- `wp-plugin-uploads`: Uploads
- `composer-plugin-cache`: Cache do Composer

### Backup e Restore

```bash
# Fazer backup
bash .devcontainer/dev-tools.sh db-backup

# Restaurar backup
bash .devcontainer/dev-tools.sh db-restore /path/to/backup.sql
```

## 🐛 Troubleshooting

### Container não inicia
1. Verifique se as portas 80, 3306, 8080 estão disponíveis
2. Reinicie o Docker Desktop
3. Execute: `docker system prune -a` (cuidado: remove todos os containers/imagens)

### Permissões de arquivo
```bash
bash .devcontainer/dev-tools.sh fix-permissions
```

### Logs não aparecem
1. Verifique se `WP_DEBUG_LOG` está ativo
2. Verifique permissões do arquivo de log
3. Use `wp config list --allow-root` para verificar configurações

### Reset completo
```bash
docker-compose down -v  # Remove volumes também
docker-compose up --build
```

## 📝 Desenvolvimento

### Criando um Plugin

1. Use o comando para criar estrutura básica:
   ```bash
   bash .devcontainer/dev-tools.sh create-plugin "Nome do Plugin"
   ```

2. Edite o arquivo principal do plugin
3. Desenvolva suas funcionalidades
4. Teste usando Query Monitor e logs de debug

### Boas Práticas

- Use hooks do WordPress (actions/filters)
- Sanitize todas as entradas de dados
- Escape todas as saídas
- Use transients para cache
- Implemente uninstall.php para limpeza
- Siga padrões de codificação WordPress

## 🆘 Suporte

Para problemas com o ambiente:

1. Verifique os logs: `bash .devcontainer/dev-tools.sh debug-logs`
2. Verifique configurações: `bash .devcontainer/dev-tools.sh wp-config`
3. Reinicie os containers: `docker-compose restart`

## 📚 Recursos Úteis

- [WordPress Developer Handbook](https://developer.wordpress.org/)
- [WP-CLI Documentation](https://wp-cli.org/)
- [Plugin Development Best Practices](https://developer.wordpress.org/plugins/) 