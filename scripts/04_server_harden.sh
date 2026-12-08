ADMIN_IP=10.0.7.100

# AUD-01: install updates and turn on automatic security updates
apt update
apt full-upgrade -y
apt install -y unattended-upgrades
dpkg-reconfigure -f noninteractive unattended-upgrades

# AUD-04: fail2ban bans an IP for 15 minutes after 5 wrong SSH passwords
apt install -y fail2ban
cp ../configs/fail2ban/sshd.local /etc/fail2ban/jail.d/sshd.local
systemctl enable fail2ban
systemctl restart fail2ban

# AUD-05: password ageing, stronger password hashing and a safer umask
sed -i 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS 90/' /etc/login.defs
sed -i 's/^PASS_MIN_DAYS.*/PASS_MIN_DAYS 1/' /etc/login.defs
sed -i 's/^UMASK.*/UMASK 027/' /etc/login.defs
echo "SHA_CRYPT_MIN_ROUNDS 5000" >> /etc/login.defs

# AUD-03: SSH hardening (no root login, fewer tries, more logging)
cp ../configs/ssh/99-hardening.conf /etc/ssh/sshd_config.d/99-hardening.conf
sshd -t
systemctl restart ssh

# AUD-02: firewall, SSH only from the admin Mac
apt install -y ufw
ufw default deny incoming
ufw default allow outgoing
ufw allow from $ADMIN_IP to any port 22 proto tcp
ufw --force enable
ufw status verbose
