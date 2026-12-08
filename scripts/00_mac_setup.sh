# Run on MacBook. Installs Nmap and makes the evidence folder.
brew install nmap
mkdir -p ~/evidence
echo "Done. Nmap version:"; nmap --version | head -n 1
