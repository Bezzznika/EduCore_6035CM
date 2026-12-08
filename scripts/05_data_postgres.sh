SERVER=10.0.7.121

apt update
apt install -y postgresql openssl

# Self-signed TLS certificate for the database
mkdir -p /etc/postgresql/tls
openssl req -x509 -newkey rsa:4096 -nodes -days 365 -subj "/CN=$SERVER" \
  -keyout /etc/postgresql/tls/server.key -out /etc/postgresql/tls/server.crt
chown postgres:postgres /etc/postgresql/tls/server.*
chmod 600 /etc/postgresql/tls/server.key

# Our settings: TLS on, scram-sha-256 passwords, log connections
cp ../configs/postgresql/99-hardening.conf /etc/postgresql/16/main/conf.d/99-hardening.conf
# Who may connect: only moodle_app from this server, and only over TLS
cp ../configs/postgresql/pg_hba.conf /etc/postgresql/16/main/pg_hba.conf
systemctl restart postgresql

# Create the Moodle database user with a random password (kept only in /root)
PASSWORD=$(openssl rand -hex 16)
sudo -u postgres psql -c "CREATE ROLE moodle_app LOGIN PASSWORD '$PASSWORD';"
sudo -u postgres createdb -O moodle_app -E UTF8 moodle_db
echo "$PASSWORD" > /root/moodle_db_password.txt
chmod 600 /root/moodle_db_password.txt

# Firewall: PostgreSQL only from the server itself
ufw allow from $SERVER to any port 5432 proto tcp
