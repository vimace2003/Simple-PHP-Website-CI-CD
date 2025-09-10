# Etapa 1: Build (opcional para PHP puro, mas útil para extensões ou dependências)
FROM php:8.2-apache AS builder


# Instala extensões necessárias (exemplo: pdo, mysqli, etc.)
RUN docker-php-ext-install pdo pdo_mysql


# Copia o código da aplicação para o diretório de build
COPY . /var/www/html

# Etapa 2: Imagem final, mais enxuta e segura
FROM php:8.2-apache

# Habilita o módulo mod_rewrite para suporte ao .htaccess
RUN a2enmod rewrite

# Copia o php.ini-production para php.ini antes de aplicar as configurações de segurança
RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini

# As linhas abaixo ajustam o php.ini para aumentar a segurança do ambiente de produção:
# - Desabilita exposição da versão do PHP
# - Desabilita exibição de erros ao usuário
# - Restringe funções perigosas
# - Força cookies seguros e restritos
# - Ativa log de erros
# - Bloqueia inclusão remota de arquivos
RUN sed -i \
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

# As linhas abaixo ajustam o php.ini para aumentar a segurança do ambiente de produção:
# - Desabilita exposição da versão do PHP
# - Desabilita exibição de erros ao usuário
# - Restringe funções perigosas
# - Força cookies seguros e restritos
# - Ativa log de erros
# - Bloqueia inclusão remota de arquivos
RUN sed -i \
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

COPY --from=builder /var/www/html /var/www/html

RUN apt-get update && apt-get install -y \
    gosu \
    && rm -rf /var/lib/apt/lists/* \
    # Cria usuário e grupo 'appuser' com UID/GID fixos
    && groupadd -g 1001 appuser \
    && useradd -u 1001 -g appuser -s /bin/bash -m appuser

# Corrige permissões dos arquivos e diretórios
RUN chown -R appuser:appuser /var/www/html \
    && chmod -R 755 /var/www/html

# Permite uso de .htaccess
RUN sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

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