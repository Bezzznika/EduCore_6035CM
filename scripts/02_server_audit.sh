# Lynis security audit
lynis audit system

# Hardening index only
grep hardening_index /var/log/lynis-report.dat

# Which ports are listening
ss -tlnp

# Firewall status
ufw status verbose

# Important SSH settings
sshd -T | grep -E "permitrootlogin|passwordauthentication|maxauthtries|loglevel"

# fail2ban status
fail2ban-client status sshd
