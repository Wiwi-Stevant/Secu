#!/bin/sh
set -eu

if ! id jdoe >/dev/null 2>&1; then
    useradd --no-create-home --shell /usr/sbin/nologin jdoe
fi

if pdbedit -L jdoe >/dev/null 2>&1; then
    printf '%s\n%s\n' 'Summer2024!' 'Summer2024!' | smbpasswd -s jdoe
else
    printf '%s\n%s\n' 'Summer2024!' 'Summer2024!' | smbpasswd -s -a jdoe
fi
chown -R nobody:nogroup /srv/samba/public
chmod -R a=rX /srv/samba/public
chown -R jdoe:jdoe /srv/samba/staff
chmod -R u=rX,go= /srv/samba/staff

exec smbd --foreground --no-process-group
