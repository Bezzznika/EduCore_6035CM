apt update
apt install -y restic

# Backup folders and a random backup password (keep a copy of it off the server!)
mkdir -p /srv/backups /var/backups/moodle
chmod 700 /srv/backups /var/backups/moodle
openssl rand -base64 32 > /root/.restic-password
chmod 600 /root/.restic-password

# Create the encrypted backup repository
restic -r /srv/backups/restic-repo --password-file /root/.restic-password init

# The backup script and the daily timer
cp ../configs/backup/moodle-backup.sh /usr/local/sbin/moodle-backup.sh
chmod 700 /usr/local/sbin/moodle-backup.sh
cp ../configs/systemd/moodle-backup.service ../configs/systemd/moodle-backup.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now moodle-backup.timer

# Take the first backup now and check it
/usr/local/sbin/moodle-backup.sh
restic -r /srv/backups/restic-repo --password-file /root/.restic-password snapshots
restic -r /srv/backups/restic-repo --password-file /root/.restic-password check