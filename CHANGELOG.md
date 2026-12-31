## 3.8.1 2026-12-31 <prasil.honza at gmail dot com>

   ### Fixed
      - OAuth2 login crashed with `Interface "Psr\Http\Message\RequestFactoryInterface" not found`


## 3.8.0 2026-12-31 <prasil.honza at gmail dot com>

   ### Security
      - PHP 8.2 -> 8.4.29. Fixes PHP2Shell (CVE-2026-109618, CVE-2026-109619) and the
        critical PHP fixes released on 2026-11-19 and 2026-12-17. PHP 8.2 is EOL on 2026-12-31.
      - osTicket v1.18.3 -> v1.18.5 (security fixes from v1.18.4 and v1.18.5)
      - Build fails if the installed PHP is older than 8.4.29

   ### Changed
      - Base image is now `nfrastack/nginx-php-fpm` on Debian Bookworm, pinned by digest.
        `tiredofit/nginx-php-fpm` is no longer available and Bullseye gets no new PHP builds.
      - PHP extension variables are now `PHP_MODULE_ENABLE_*` (was `PHP_ENABLE_*`)
      - Warn on start when the files in the webroot do not match the image's osTicket version

   ### Removed
      - Field Radio Buttons plugin, its repository no longer exists
      - Overrides for bugs in the old base image (`20-php-fpm`, `php-fpm.conf`)


## 3.7.0 2026-04-27 <prasil.honza at gmail dot com>

   ### Changed
      - Bump default `OSTICKET_VERSION` to `v1.18.3` (latest stable, released 2026-01-15)
      - Update `IMAGE_NAME` / `IMAGE_REPO_URL` labels to point at fork (janprasil/docker-osticket)

   ### Added
      - GitHub Actions workflow to build and publish image to GitHub Container Registry (ghcr.io)

   ### Fixed
      - Ship a static `/etc/nginx/snippets/php-fpm.conf` so the image works even
        when the (now-EOL) base image's templating step doesn't substitute
        `{{PHP_TIMEOUT}}`, which caused `nginx: [emerg] directive
        "fastcgi_read_timeout" is not terminated by ";"` and nginx restart loop.
      - Set default `PHP_TIMEOUT=180` (the base image's intended default that
        was orphaned by a typo'd source path in the upstream cont-init script).
      - Override `/etc/cont-init.d/20-php-fpm` with a fixed version. Upstream
        had three bugs that broke combined nginx+php-fpm operation:
          * sourced non-existent `/assets/defaults/10-nginx-php-fpm`
          * early-exited in the `nginx-php-fpm` standalone-mode branch (the
            default after `prepare_service`), skipping configuration entirely
          * called `phpfpm_configure_nginx-php-fpm` which does not exist
            (the real function is `phpfpm_configure_nginx`)
        Result of fix: `/etc/nginx/snippets/php-fpm-upstream.conf` is now
        generated at startup, the `php-fpm-upstream` reference resolves, and
        nginx can serve requests via the local php-fpm socket.


## 3.6.2 2023-07-30 <dave at tiredofit dot ca>

   ### Changed
      - Resolve issues with nginx configuration


## 3.6.1 2023-07-29 <jaydio@github>

   ### Changed
      - Fix spelling mistake in Dockerfile when enabling Zip extension


## 3.6.0 2023-07-28 <dave at tiredofit dot ca>

   ### Added
      - PHP 8.2 base

   ### Changed
      - Fix upstream issue with mysql command not being found due to changes in MariaDB client library
      - Rework writing cron scheduler


## 3.5.7 2023-07-27 <dave at tiredofit dot ca>

   ### Added
      - OS Ticket 1.18


## 3.5.6 2023-07-27 <dave at tiredofit dot ca>

   ### Added
      - Os Ticket 1.17.4


## 3.5.5 2023-06-05 <dekat@github>

   ### Changed
      - Fix for Admin name size check
      - Show errors on installation


## 3.5.4 2023-05-27 <dave at tiredofit dot ca>

   ### Changed
      - Fix for unterminated sed command


## 3.5.3 2023-04-14 <dave at tiredofit dot ca>

   ### Changed
      - Revert 3.5.2 and start doing 5 character checks on ADMIN_USER
      - Fix a problem with CRON_INTERVAL not being used


## 3.5.2 2023-04-14 <dave at tiredofit dot ca>

   ### Added
      - Add check for ADMIN_PASS size. Fail if <5 characters


## 3.5.1 2023-04-06 <dave at tiredofit dot ca>

   ### Added
      - Switch to PHP 8.1


## 3.5.0 2023-03-17 <dave at tiredofit dot ca>

   ### Added
      - Modernize Image
      - OsTicket 1.17.3


## 3.4.1 2022-06-23 <dave at tiredofit dot ca>

   ### Added
      - Support tiredofit/nginx:6.0.0 and tiredofit/nginx-php-fpm:7.0.0 changes


## 3.4.0 2021-11-23 <dave at tiredofit dot ca>

   ### Added
      - OSTIcket 1.15.4
      - Debian Bullseye base


## 3.3.3 2021-09-06 <eflukx@github>

   ### Fixed
      - Fix spelling mistake in Dockerfile for archiver plugin

## 3.3.2 2021-08-11 <cdhowie@github>

   ### Fixed
      - Clean NGINX_WEBROOT extra /www/ prefix from crontab

## 3.3.1 2021-08-11 <cdhowie@github>

   ### Changed
      - Cleanup composer cache
      - Cleanup Debian package cache to reduce image size 


## 3.3.0 2021-08-11 <dave at tiredofit dot ca>

   ### Added
      - Switch from Alpine to Debian base due to musl not supporting some functions OSTicket requires
      - Upgrade OSTicket to 1.15.3
      - PHP 7.4


## 3.2.1 2021-02-16 <leMail at github>

   ### Fixed
      - Removed erroneous argument in cron job


## 3.2.0 2020-06-15 <dave at tiredofit dot ca>

   ### Added
      - Update to support tiredofit/alpine 5.x.x base images


## 3.1.2 2020-01-02 <dave at tiredofit dot ca>

   ### Changed
      - Switch to php7-pecl-memcached


## 3.1.1 2020-01-02 <dave at tiredofit dot ca>

   ### Changed
      - Additional Changes to support new tiredofit/alpine base image


## 3.1.0 2019-12-29 <dave at tiredofit dot ca>

   ### Added
      - Support new tiredofit/nginx and tireofit/alpine base images


## 3.0.2 2019-12-17 <dave at tiredofit dot ca>

   ### Added
      - OSTicket 1.14.1
      - Refactored to support new tiredofit/nginx-php-fpm base image


## 3.0.1 2019-11-12 <dave at tiredofit dot ca>

* OSTicket 1.14-rc2

## 3.0 2019-09-12 <dave at tiredofit dot ca>

* Modernize Image
* Added many plugins
* OSTicket 1.14rc1
* PHP 7.3
* Alpine 3.10

## 2.8 2018-02-01 <dave at tiredofit dot ca>

* Pull sources from Github instead of mainwebsite
* Compile auth-ldap plugin

## 2.7 2018-02-01 <dave at tiredofit dot ca>

* Rebase

## 2.6 2017-10-05 <dave at tiredofit dot ca>

* Fix Broken Detection of new install

## 2.5 2017-08-29 <dave at tiredofit dot ca>

* Image Cleanup

## 2.4 2017-07-06 <dave at tiredofit dot ca>

* Added PHP_TIMEOUT

## 2.3 2017-07-03 <dave at tiredofit dot ca>

* Added PHP7-IMAP

## 2.2 2017-07-02 <dave at tiredofit dot ca>

* Build PHP7 Memcached Extension

## 2.1 2017-07-02 <dave at tiredofit dot ca>

* Sanity Checks in init scripts

## 2017-06-17 2.0 <dave at tiredofit dot ca>

* Rebase with nginx-php-fpm:7.0 with s6

## 2017-05-27 1.0 <dave at tiredofit dot ca>

* Production Stable
* Memcached Capable for Sessions
* Reset Admin Password if ENV Set upon Bootup


## 2017-05-27 0.9 <dave at tiredofit dot ca>

* Initial Release
* OSTicket 1.10
* Alpine:3.5
* PHP7
* Zabbix

