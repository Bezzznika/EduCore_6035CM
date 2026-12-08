# ufw rule set on the Ubuntu server (10.0.7.121)

ufw plays the role of a cloud "security group" for the single VM.

| # | Direction | Source | Port | Action | Added by | Why |
|---|---|---|---|---|---|---|
| default | incoming | any | any | DENY | 04_server_harden.sh | Default deny |
| default | outgoing | any | any | ALLOW | 04_server_harden.sh | APT updates, Moodle git |
| 1 | in | admin Mac IP only | 22/tcp | ALLOW | 04_server_harden.sh | Admin SSH |
| 2 | in | 10.0.7.121 (the server itself) | 5432/tcp | ALLOW | 05_data_postgres.sh | Moodle to PostgreSQL over TLS |
| 3 | in | any | 80/tcp | ALLOW | 06_moodle_https.sh | Redirect to HTTPS only |
| 4 | in | any | 443/tcp | ALLOW | 06_moodle_https.sh | Moodle over HTTPS |

Commands that rebuild it:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from <admin Mac IP> to any port 22 proto tcp comment 'Admin SSH only'
sudo ufw allow from 10.0.7.121 to any port 5432 proto tcp comment 'Moodle app to PostgreSQL TLS'
sudo ufw allow 80/tcp comment 'HTTP redirect to HTTPS'
sudo ufw allow 443/tcp comment 'Moodle HTTPS'
sudo ufw --force enable
```
