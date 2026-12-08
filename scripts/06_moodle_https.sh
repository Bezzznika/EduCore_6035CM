SERVER=10.0.7.121
DBPASS=$(cat /root/moodle_db_password.txt)

# Web server and PHP
apt update
apt install -y nginx git openssl php8.3-fpm php8.3-pgsql php8.3-curl php8.3-gd \
  php8.3-intl php8.3-mbstring php8.3-xml php8.3-zip php8.3-soap php8.3-bcmath php8.3-cli

# PHP settings Moodle needs (plus secure cookies)
echo "max_input_vars = 5000" > /etc/php/8.3/fpm/conf.d/99-moodle.ini
echo "expose_php = Off" >> /etc/php/8.3/fpm/conf.d/99-moodle.ini
echo "session.cookie_secure = 1" >> /etc/php/8.3/fpm/conf.d/99-moodle.ini
cp /etc/php/8.3/fpm/conf.d/99-moodle.ini /etc/php/8.3/cli/conf.d/99-moodle.ini
# Make PHP always use TLS when it talks to PostgreSQL
echo "env[PGSSLMODE] = require" >> /etc/php/8.3/fpm/pool.d/www.conf
systemctl restart php8.3-fpm

# Download Moodle 4.5 LTS and make the data folder
git clone --depth 1 -b MOODLE_405_STABLE https://github.com/moodle/moodle.git /var/www/moodle
mkdir -p /var/moodledata
chown -R www-data:www-data /var/moodledata
chmod 750 /var/moodledata

# Self-signed HTTPS certificate
mkdir -p /etc/nginx/tls
openssl req -x509 -newkey rsa:4096 -nodes -days 365 -subj "/CN=$SERVER" \
  -keyout /etc/nginx/tls/moodle.key -out /etc/nginx/tls/moodle.crt
chmod 600 /etc/nginx/tls/moodle.key

# Nginx site: HTTP redirects to HTTPS, TLS 1.2/1.3 only, HSTS
cp ../configs/nginx/moodle.conf /etc/nginx/sites-available/moodle.conf
ln -s /etc/nginx/sites-available/moodle.conf /etc/nginx/sites-enabled/moodle.conf
rm /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx

# Install Moodle from the command line (admin password saved in /root)
ADMINPASS="$(openssl rand -hex 8)Aa1!"
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/install.php \
  --non-interactive --agree-license --wwwroot=https://$SERVER --dataroot=/var/moodledata \
  --dbtype=pgsql --dbhost=$SERVER --dbname=moodle_db --dbuser=moodle_app --dbpass=$DBPASS \
  --fullname="EduCore LMS" --shortname=EduCore \
  --adminuser=admin --adminpass=$ADMINPASS --adminemail=admin@example.invalid
echo "$ADMINPASS" > /root/moodle_admin_password.txt
chmod 600 /root/moodle_admin_password.txt

# Password policy, lockout after 5 wrong tries, and TOTP MFA
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --name=passwordpolicy --set=1
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --name=minpasswordlength --set=12
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --name=lockoutthreshold --set=5
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --name=lockoutduration --set=900
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --name=cookiesecure --set=1
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --component=tool_mfa --name=enabled --set=1
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --component=factor_totp --name=enabled --set=1
sudo -u www-data PGSSLMODE=require php /var/www/moodle/admin/cli/cfg.php --component=factor_totp --name=weight --set=100

# Moodle cron runs every minute
cp ../configs/systemd/moodle-cron.service ../configs/systemd/moodle-cron.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now moodle-cron.timer

# Firewall: open the web ports
ufw allow 80/tcp
ufw allow 443/tcp
