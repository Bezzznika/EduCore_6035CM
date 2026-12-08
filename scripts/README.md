# Scripts

Each script is a list of the commands we ran, with comments. Run them in this order.
The server scripts copy files from `../configs`, so first copy the whole repository to the server
and run them from inside the `scripts` folder:

```bash
git clone <repository-link>
cd educore-private-cloud/scripts
```

| # | Where | Command | What it does |
|---|---|---|---|
| 00 | Mac | `bash 00_mac_setup.sh` | Installs Nmap |
| 01 | Server | `sudo bash 01_server_install_tools.sh` | Installs Lynis and Nmap |
| 02 | Server | `sudo bash 02_server_audit.sh` | Lynis audit, ports, firewall, SSH (run before and after hardening) |
| 03 | Mac | `bash 03_mac_nmap_scan.sh` | Nmap scan of the server from outside (before and after) |
| 04 | Server | `sudo bash 04_server_harden.sh` | Updates, fail2ban, password rules, SSH hardening, firewall (edit ADMIN_IP first) |
| 05 | Server | `sudo bash 05_data_postgres.sh` | PostgreSQL with TLS required |
| 06 | Server | `sudo bash 06_moodle_https.sh` | Nginx HTTPS, Moodle 4.5, password policy, lockout, TOTP MFA |
| 07 | Server | `sudo bash 07_restic_backup.sh` | Encrypted nightly Restic backups |
| 08 | Server | `sudo bash 08_dr_drill.sh` | Disaster recovery drill: backup, delete the database, restore, compare |

Server IP: 10.0.7.121 (Ubuntu Server 24.04). Passwords are created on the server and kept only in `/root`; they are never put in Git.
