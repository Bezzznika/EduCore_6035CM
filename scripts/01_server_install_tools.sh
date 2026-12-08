# Run on the Ubuntu server: sudo bash 01_server_install_tools.sh
apt-get update
apt-get install -y lynis nmap curl dnsutils
REAL_USER="${SUDO_USER:-$USER}"
sudo -u "$REAL_USER" mkdir -p "/home/$REAL_USER/evidence"
echo "Done."
lynis show version
nmap --version | head -n 1
