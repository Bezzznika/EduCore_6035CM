#!/bin/bash
# Disaster recovery drill. Run on the Ubuntu server: sudo bash 08_dr_drill.sh

REPO=/srv/backups/restic-repo
PASS=/root/.restic-password

echo "Step 1: grades before the failure  $(date +%T)"
sudo -u postgres psql -d moodle_db -At -c "SELECT id, userid, finalgrade FROM mdl_grade_grades ORDER BY id;" | sha256sum

echo "Step 2: fresh backup  $(date +%T)"
/usr/local/sbin/moodle-backup.sh
restic -r $REPO --password-file $PASS snapshots --latest 1

echo "Step 3: simulate the failure (delete the database)  $(date +%T)"
sudo -u postgres psql -c "DROP DATABASE moodle_db WITH (FORCE);"
read -p "Moodle is now broken. Take a screenshot, then press Enter to restore..."

echo "Step 4: restore from the backup  $(date +%T)"
rm -rf /tmp/restore
restic -r $REPO --password-file $PASS restore latest --target /tmp/restore
sudo -u postgres createdb -O moodle_app -E UTF8 moodle_db
sudo -u postgres pg_restore -d moodle_db --no-owner --role=moodle_app /tmp/restore/var/backups/moodle/moodle_db.dump
sudo -u www-data php /var/www/moodle/admin/cli/maintenance.php --disable
echo "Restore finished  $(date +%T)"

echo "Step 5: grades after the restore (must match step 1)"
sudo -u postgres psql -d moodle_db -At -c "SELECT id, userid, finalgrade FROM mdl_grade_grades ORDER BY id;" | sha256sum

echo "Step 6: a wrong password cannot open the backups"
echo "wrong-password" > /tmp/wrong.txt
restic -r $REPO --password-file /tmp/wrong.txt snapshots
