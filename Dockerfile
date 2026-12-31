# Pinned: newer debian_trixie builds of this tag family ship an older, vulnerable PHP.
FROM docker.io/nfrastack/nginx-php-fpm:8.4-debian_bookworm@sha256:24743b310f0fc85daef325da5d8e7897210644f8127b2c7328f73fae9a1c530a
LABEL maintainer="Dave Conroy (github.com/tiredofit)"

ARG OSTICKET_VERSION
ARG OSTICKET_PLUGINS_VERSION

ENV OSTICKET_VERSION=${OSTICKET_VERSION:-"v1.18.5"} \
    OSTICKET_PLUGINS_VERSION=${OSTICKET_PLUGINS_VERSION:-"develop"} \
    OSTICKET_REPO_URL=${OSTICKET_REPO_URL:-"https://github.com/osticket/osticket"} \
    OSTICKET_PLUGINS_REPO_URL=${OSTICKET_REPO_URL:-"https://github.com/osTicket/osTicket-plugins"} \
    DB_PREFIX=ost_ \
    DB_PORT=3306 \
    CRON_INTERVAL=10 \
    MEMCACHE_PORT=11211 \
    PHP_TIMEOUT=180 \
    PHP_MODULE_ENABLE_CURL=TRUE \
    PHP_MODULE_ENABLE_FILEINFO=TRUE \
    PHP_MODULE_ENABLE_IMAP=TRUE \
    PHP_MODULE_ENABLE_LDAP=TRUE \
    PHP_MODULE_ENABLE_MYSQLI=TRUE \
    PHP_MODULE_ENABLE_ZIP=TRUE \
    PHP_ENABLE_CREATE_SAMPLE_PHP=FALSE \
    PHPFPM_USER=nginx \
    PHPFPM_LOG_ERROR_PATH=/www/logs/php-fpm/ \
    PHPFPM_POOL_DEFAULT_LOG_PATH=/www/logs/php-fpm/ \
    NGINX_CREATE_SAMPLE_HTML=FALSE \
    NGINX_ENABLE_DENY_HIDDEN_FILES=TRUE \
    NGINX_ENABLE_EXPLOIT_PROTECTION=TRUE \
    NGINX_INDEX_FILE=index.php \
    NGINX_LOG_ACCESS_PATH=/www/logs/nginx/ \
    NGINX_LOG_BLOCKED_PATH=/www/logs/nginx/ \
    NGINX_LOG_ERROR_PATH=/www/logs/nginx/ \
    NGINX_SITE_ENABLED=osticket \
    NGINX_WEBROOT=/www/osticket \
    CONTAINER_ENABLE_MESSAGING=TRUE \
    IMAGE_NAME="janprasil/docker-osticket" \
    IMAGE_REPO_URL="https://github.com/janprasil/docker-osticket/"

### Dependency Installation
RUN source /container/base/functions/container/build && \
    set -x && \
    mkdir -p "/container/build/${IMAGE_NAME/\//_}" && \
    package update && \
    package upgrade && \
    package install  \
                    git \
                    libldap-common \
                    openssl \
                    tar \
                    wget \
                    zlib1g \
                    && \
    # Fail the build if apt did not deliver a PHP with the 2026-12-17 security fixes
    php -r 'exit(version_compare(PHP_VERSION, "8.4.29", "<") ? 1 : 0);' && \
    \
### Download & Prepare OSTicket for Install
    clone_git_repo "${OSTICKET_REPO_URL}" "${OSTICKET_VERSION}" /assets/install && \
    echo "${OSTICKET_VERSION}" > /assets/install/include/.image-version && \
    chown -R nginx:www-data /assets/install && \
    chmod -R a+rX /assets/install/ && \
    chmod -R u+rw /assets/install/ && \
    mv /assets/install/setup /assets/install/setup_hidden && \
    chown -R root:root /assets/install/setup_hidden && \
    chmod 700 /assets/install/setup_hidden && \
    \
# Setup Official Plugins
    clone_git_repo "${OSTICKET_PLUGINS_REPO_URL}" "${OSTICKET_PLUGINS_VERSION}" /usr/src/plugins && \
    php make.php hydrate && \
    for plugin in $(find * -maxdepth 0 -type d ! -path doc ! -path lib); do cp -r ${plugin} /assets/install/include/plugins; done; \
    cp -R /usr/src/plugins/*.phar /assets/install/include/plugins/ && \
    # The autoloader looks for the PSR-17 interfaces in Message, the plugins ship them in Factory
    for plugin in auth-oauth2 storage-s3; do cp /assets/install/include/plugins/${plugin}/lib/Psr/Http/Factory/*.php /assets/install/include/plugins/${plugin}/lib/Psr/Http/Message/ || exit 1; done && \
    cd / && \
    \
# Add Community Plugins
    ## Archiver
    clone_git_repo https://github.com/clonemeagain/osticket-plugin-archiver master /assets/install/include/plugins/archiver && \
    ## Attachment Preview
    clone_git_repo  https://github.com/clonemeagain/attachment_preview master /assets/install/include/plugins/attachment-preview && \
    ## Auto Closer
    clone_git_repo  https://github.com/clonemeagain/plugin-autocloser master /assets/install/include/plugins/auto-closer && \
    ## Fetch Note
    clone_git_repo  https://github.com/bkonetzny/osticket-fetch-note master /assets/install/include/plugins/fetch-note && \
    ## Mentioner
    clone_git_repo  https://github.com/clonemeagain/osticket-plugin-mentioner master /assets/install/include/plugins/mentioner && \
    ## Multi LDAP Auth
    clone_git_repo  https://github.com/philbertphotos/osticket-multildap-auth master /assets/install/include/plugins/multi-ldap && \
    mv /assets/install/include/plugins/multi-ldap/multi-ldap/* /assets/install/include/plugins/multi-ldap/ && \
    rm -rf /assets/install/include/plugins/multi-ldap/multi-ldap && \
    ## Prevent Autoscroll
    clone_git_repo  https://github.com/clonemeagain/osticket-plugin-preventautoscroll master /assets/install/include/plugins/prevent-autoscroll && \
    ## Rewriter
    clone_git_repo  https://github.com/clonemeagain/plugin-fwd-rewriter master /assets/install/include/plugins/rewriter && \
    ## Slack
    clone_git_repo  https://github.com/clonemeagain/osticket-slack master /assets/install/include/plugins/slack && \
    ## Teams (Microsoft)
    clone_git_repo  https://github.com/ipavlovi/osTicket-Microsoft-Teams-plugin master /assets/install/include/plugins/teams && \
    \
    ### Log Miscellany Installation
    touch /var/log/msmtp.log && \
    chown nginx:www-data /var/log/msmtp.log && \
   \
## Cleanup
    package cleanup && \
    rm -rf \
            /root/.composer \
            /tmp/* \
            /usr/src/*

COPY install /
