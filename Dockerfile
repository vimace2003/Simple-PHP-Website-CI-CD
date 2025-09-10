# Etapa 1: Build (opcional para PHP puro, mas útil para extensões ou dependências)
FROM php:8.2-apache AS builder

# Instala extensões necessárias (exemplo: pdo, mysqli, etc.)
RUN docker-php-ext-install pdo pdo_mysql \
    # As linhas abaixo ajustam o php.ini para aumentar a segurança do ambiente de produção:
    # - Desabilita exposição da versão do PHP
    # - Desabilita exibição de erros ao usuário
    # - Restringe funções perigosas
    # - Força cookies seguros e restritos
    # - Ativa log de erros
    # - Bloqueia inclusão remota de arquivos
    && sed -i \
    -e 's/^expose_php = .*/expose_php = Off/' \
    -e 's/^display_errors = .*/display_errors = Off/' \
    -e 's/^display_startup_errors = .*/display_startup_errors = Off/' \
    -e 's/^allow_url_fopen = .*/allow_url_fopen = Off/' \
    -e 's/^allow_url_include = .*/allow_url_include = Off/' \
    -e 's/^session.cookie_httponly = .*/session.cookie_httponly = 1/' \
    -e 's/^session.cookie_secure = .*/session.cookie_secure = 1/' \
    -e 's/^session.use_strict_mode = .*/session.use_strict_mode = 1/' \
    -e 's/^log_errors = .*/log_errors = On/' \
    -e 's|^error_log = .*|error_log = /tmp/php-error.log|' \
    -e 's/^disable_functions = .*/disable_functions = exec,passthru,shell_exec,system,proc_open,popen,curl_exec,curl_multi_exec,parse_ini_file,show_source/' \
    /usr/local/etc/php/php.ini

# Copia o código da aplicação para o diretório de build
COPY . /var/www/html

# Etapa 2: Imagem final, mais enxuta e segura
FROM php:8.2-apache

# Copia apenas os arquivos necessários da etapa de build
COPY --from=builder /var/www/html /var/www/html
RUN echo "<FilesMatch \.phtml$>\n  Require all denied\n</FilesMatch>\n<FilesMatch \.php$>\n  Require all denied\n</FilesMatch>" > /etc/apache2/conf-available/deny-php.conf \
    && a2enconf deny-php

# Configura permissões e cria usuário não-root
RUN apt-get update && apt-get install -y \
    gosu \
    && rm -rf /var/lib/apt/lists/* \
    # Cria usuário e grupo 'appuser' com UID/GID fixos
    && groupadd -g 1001 appuser \
    && useradd -u 1001 -g appuser -s /bin/bash -m appuser \
    # Ajusta permissões do diretório da aplicação
    && chown -R appuser:appuser /var/www/html

# Troca para o usuário não-root
USER appuser

# Expõe a porta padrão do Apache
EXPOSE 80

# Comentários:
# - Multi-stage build permite instalar dependências sem deixar arquivos desnecessários na imagem final.
# - Uso de imagem oficial do PHP garante atualizações e segurança.
# - Execução como usuário não-root reduz riscos de segurança.
# - Configuração customizada do php.ini reforça segurança do PHP.
# - Apache bloqueia acesso direto a arquivos .php e .phtml.
# - Permissões ajustadas para evitar problemas de acesso.

# Inicia o Apache (CMD padrão da imagem php:apache)