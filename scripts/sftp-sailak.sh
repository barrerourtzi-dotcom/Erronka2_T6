#!/bin/bash
# =====================================================================
#  sftp-sailak.sh - SFTP erabiltzaileak eta sail-taldeak sortu
#  Erabilera (root): bash sftp-sailak.sh
#  Erabiltzaile bakoitzak: karpeta pribatua + bere sailaren karpeta
#  partekatua (bind mount bidez chroot barruan).
# =====================================================================
set -e
LOG=/var/log/sftp-sailak.log
SAILAK_ERROA=/srv/sftp-sailak

# erabiltzailea:saila
ERABILTZAILEAK="obravo:it jlopez:finantzak iherran:erosketak"

getent group sftpusers >/dev/null || groupadd sftpusers
mkdir -p "$SAILAK_ERROA"
chown root:root "$SAILAK_ERROA"; chmod 755 "$SAILAK_ERROA"

for SARRERA in $ERABILTZAILEAK; do
    U=${SARRERA%%:*}
    S=${SARRERA##*:}
    T="sftp-$S"

    # 1. Sailaren taldea eta karpeta partekatua
    getent group "$T" >/dev/null || groupadd "$T"
    mkdir -p "$SAILAK_ERROA/$S"
    chown root:"$T" "$SAILAK_ERROA/$S"
    chmod 2770 "$SAILAK_ERROA/$S"          # taldeak bakarrik; setgid: fitxategi berriak taldearenak

    # 2. Erabiltzailea (kontsolarik gabe, chroot barruan etxea = /)
    if ! id "$U" >/dev/null 2>&1; then
        useradd -g sftpusers -G "$T" -s /usr/sbin/nologin -M -d / "$U"
        echo "Pasahitza $U erabiltzailearentzat:"
        passwd "$U"
        echo "$(date '+%F %T') $U sortuta ($T)" >> "$LOG"
    else
        usermod -a -G sftpusers,"$T" "$U"
        echo "$(date '+%F %T') $U bazegoen, taldeak eguneratuta ($T)" >> "$LOG"
    fi

    # 3. Chroot-a eta karpeta pribatua
    mkdir -p "/sftp/$U/fitxategiak" "/sftp/$U/saila"
    chown root:root "/sftp/$U";            chmod 755 "/sftp/$U"
    chown "$U":sftpusers "/sftp/$U/fitxategiak"; chmod 700 "/sftp/$U/fitxategiak"

    # 4. Sailaren karpeta chroot barruan muntatu (eta fstab-en gorde)
    LERROA="$SAILAK_ERROA/$S /sftp/$U/saila none bind 0 0"
    grep -qF "$LERROA" /etc/fstab || echo "$LERROA" >> /etc/fstab
    mountpoint -q "/sftp/$U/saila" || mount --bind "$SAILAK_ERROA/$S" "/sftp/$U/saila"
done

echo "===== Taldeak ====="
getent group sftpusers sftp-it sftp-finantzak sftp-erosketak
echo "===== Karpetak ====="
ls -ld /sftp/*/ /sftp/*/fitxategiak /sftp/*/saila "$SAILAK_ERROA"/*
