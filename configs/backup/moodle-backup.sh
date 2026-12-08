#!/bin/bash
# /usr/local/sbin/moodle-backup.sh  (copied to the server by scripts/07_restic_backup.sh)
# Puts Moodle in maintenance mode, dumps the database and backs everything up with Restic.

REPO=/srv/backups/restic-repo
PASS=/root/.restic-password

echo "Backup started: $(date)"
sudo -u www-data php /var/www/moodle/admin/cli/maintenance.php --enable
sudo -u postgres pg_dump -Fc moodle_db > /var/backups/moodle/moodle_db.dump
restic -r $REPO --password-file $PASS backup /var/backups/moodle/moodle_db.dump /var/moodledata /var/www/moodle/config.php /etc/nginx/sites-available
sudo -u www-data php /var/www/moodle/admin/cli/maintenance.php --disable

# Keep 24 hourly, 14 daily, 4 weekly and 3 monthly backups
restic -r $REPO --password-file $PASS forget --prune --keep-hourly 24 --keep-daily 14 --keep-weekly 4 --keep-monthly 3
echo "Backup finished: $(date)"
