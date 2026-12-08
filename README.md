# EduCore Private Cloud (UDE6035CM)

Secure, self-hosted learning platform (Moodle) for the university UDEA, Tashkent,
built for the module **Security and Compliance in the Cloud (UDE6035CM)**.

The platform is a proof of concept that runs on **one Ubuntu Server VM in Oracle VirtualBox on a MacBook**.
The brief allows VirtualBox + Ubuntu Server when public cloud resources are not available.
No AWS, Azure or GCP services are used, so all data stays on local hardware.

## What is built

| Layer | What we use | Security controls |
|---|---|---|
| Virtualisation | Oracle VirtualBox on Apple MacBook Pro (M3 Pro) | One VM, bridged adapter, VirtualBox snapshots before each change |
| Server | Ubuntu Server LTS, static IP **10.0.7.121** | Automatic security updates, password ageing, umask 027 |
| Firewall ("security group") | ufw | Default deny; 22 from the admin Mac only; 80 and 443 open; 5432 only from the server itself |
| Admin access | OpenSSH | No root login, keys, MaxAuthTries 3, verbose logs, fail2ban (5 tries, 15 min ban) |
| Web server | Nginx | HTTPS only (TLS 1.2/1.3), HTTP 301 to HTTPS, HSTS, security headers, login rate limit |
| Application | Moodle LMS (PHP-FPM) | 12-character password policy, lockout after 5 failures, built-in TOTP MFA, Moodle roles (RBAC) |
| Database | PostgreSQL 18 | TLS required (`hostssl`), non-TLS rejected, scram-sha-256, connection logging |
| Backup and DR | Restic + systemd timer | AES-256 encrypted repository, daily 02:00 (hourly in exams), retention policy, timed restore drill |
| Audit | Nmap (from the Mac), Lynis (on the server) | Before and after hardening |

## Diagrams

All diagrams were made in draw.io. The `.drawio` source files are in [`diagrams/`](diagrams/); open them at https://app.diagrams.net.

### Cloud architecture
![Cloud architecture](diagrams/01_cloud_architecture.png)

### Network diagram
![Network diagram](diagrams/02_network_diagram.png)

### Data flow and encryption
![Data flow and encryption](diagrams/03_data_flow_and_encryption.png)

### Backup and DR drill
![Backup and DR drill](diagrams/04_backup_and_dr_drill.png)

### Risk matrix (5x5)
![Risk matrix](diagrams/05_risk_matrix_5x5.png)

### BIA dependency map
![BIA dependency map](diagrams/06_bia_dependency_map.png)

## Repository layout

```
scripts/     Numbered Bash scripts that build, harden, audit and back up the server (run in order)
configs/     Reference copies of every config file the scripts write (no secrets)
diagrams/    draw.io source files and PNG exports
```

## How to rebuild the server

Full table in [`scripts/README.md`](scripts/README.md). In short:

```bash
# On the server
git clone <repository-link>
cd educore-private-cloud/scripts
sudo bash 01_server_install_tools.sh
sudo bash 02_server_audit.sh          # audit before hardening
sudo bash 04_server_harden.sh         # edit ADMIN_IP inside first
sudo bash 05_data_postgres.sh
sudo bash 06_moodle_https.sh
sudo bash 07_restic_backup.sh
sudo bash 02_server_audit.sh          # audit after hardening

# On the Mac
bash 00_mac_setup.sh
bash 03_mac_nmap_scan.sh
```

Moodle 4.5 LTS needs PHP 8.3, which comes with Ubuntu 24.04.

## Results

| Measure | Before | After |
|---|---|---|
| Lynis hardening index | 65 | 71 |

Full audit findings and the DR drill results are in the Security Audit and DR Plan report. Results may very depending on the installation configuration and version

## Automation choice

The brief asks for one automation technology. We use **Git** for version control plus **numbered, re-runnable Bash scripts**
for server configuration. With one server, Ansible or Docker would add complexity without much benefit;
an Ansible version of the same steps is listed as future work for a multi-server production build.

## Secrets

No password, key or certificate is stored in this repository. The scripts generate them on the server and keep them in
`/root` with `chmod 600`. `.gitignore` blocks keys, dumps, disk images and password files.

## Team

| Member | Role |
|---|---|
| Mardonqulov Behruzbek | Infrastructure / DevOps lead, DR incident commander |
| Murodjonov Ibrohimali | Network and security architect, security audit |
| Zubaydullaev Anvar | IAM and application lead (Moodle, PostgreSQL) |
| Xojayev Yo'ldoshbek | BIA, monitoring, compliance and report editor |
