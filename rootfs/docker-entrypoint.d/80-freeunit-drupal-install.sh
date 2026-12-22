#!/bin/sh
# First install for one writer on a dedicated MariaDB database.

set -eu
. /usr/local/lib/freeunit-drupal/lib.sh

freeunit_drupal_flag_enabled FREEUNIT_DRUPAL_INSTALL || exit 0
[ ! -S "$UNIT_CONTROL_SOCKET" ] || freeunit_drupal_die "installation refused in web role"

fd_profile=${FREEUNIT_DRUPAL_INSTALL_PROFILE:-minimal}
fd_locale=${FREEUNIT_DRUPAL_INSTALL_LOCALE:-en}
case "$fd_profile" in
    [!a-z]* | *[!a-z0-9_]*) freeunit_drupal_die "invalid installation profile" ;;
esac
case "$fd_locale" in
    *[!A-Za-z0-9-]* | *--* | *- | -*) freeunit_drupal_die "invalid installation locale" ;;
esac
case "${fd_locale%%-*}" in
    *[!A-Za-z]*) freeunit_drupal_die "invalid installation locale" ;;
esac

freeunit_drupal_wait_for_db
if _fd_bootstrap_successful; then
    freeunit_drupal_log_notice "Drupal already installed, skipping installation"
    exit 0
fi

# Failed bootstrap can mean a damaged site. Drush drops tables on reinstall.
fd_query="SELECT IF(DATABASE() IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM information_schema.tables WHERE table_schema = DATABASE()
), 'EMPTY_SCHEMA', 'REFUSE')"
if ! fd_schema=$(freeunit_drupal_drush sql:query "$fd_query" --extra=--skip-column-names) \
    || [ "$fd_schema" != EMPTY_SCHEMA ]; then
    freeunit_drupal_die "cannot verify empty database; refusing installation"
fi

# Drush prints both the generated password and a one-time login URL.
freeunit_drupal_drush site:install "$fd_profile" --locale="$fd_locale" --yes >/dev/null 2>&1 \
    || freeunit_drupal_die "site:install failed (exit $?)"
_fd_bootstrap_successful || freeunit_drupal_die "bootstrap failed after installation"
freeunit_drupal_log_notice "Drupal installation complete"
