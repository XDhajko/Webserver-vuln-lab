#!/bin/bash
# TENTO SKRIPT SPUSTITE VO WSL
# Rieši problém s oprávneniami 0777 na NTFS diskoch pre SSH kľúče

# 1. Vytvoríme bezpečný priečinok v domovskom adresári WSL (nie na /mnt/c/...)
KEY_DIR="$HOME/.vagrant_keys/bvi_projekt"
mkdir -p "$KEY_DIR"

echo "Kopírujem SSH kľúče do $KEY_DIR..."

# 2. Skopírujeme kľúče (ignorujeme chyby ak súbor neexistuje, aby skript nezhavaroval)
if [ -f .vagrant/machines/apache/virtualbox/private_key ]; then
    cp .vagrant/machines/apache/virtualbox/private_key "$KEY_DIR/apache.key"
fi

if [ -f .vagrant/machines/nginx/virtualbox/private_key ]; then
    cp .vagrant/machines/nginx/virtualbox/private_key "$KEY_DIR/nginx.key"
fi

if [ -f .vagrant/machines/ols/virtualbox/private_key ]; then
    cp .vagrant/machines/ols/virtualbox/private_key "$KEY_DIR/ols.key"
fi

# 3. Nastavíme prísne oprávnenia (teraz to pôjde, lebo sme v Linux FS)
chmod 600 "$KEY_DIR"/*.key

echo "Generujem inventory_wsl.ini..."

# 4. Vytvoríme nový inventory súbor odkazujúci na bezpečné kľúče
cat > inventory_wsl.ini <<EOL
[apache]
192.168.56.10 ansible_user=vagrant ansible_ssh_private_key_file=$KEY_DIR/apache.key

[nginx]
192.168.56.11 ansible_user=vagrant ansible_ssh_private_key_file=$KEY_DIR/nginx.key

[ols]
192.168.56.12 ansible_user=vagrant ansible_ssh_private_key_file=$KEY_DIR/ols.key

[all:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
EOL

echo "--------------------------------------------------------"
echo "HOTOVO! Teraz spustite Ansible pomocou nového inventory:"
echo ""
echo "ansible-playbook -i inventory_wsl.ini ansible/site.yml --tags \"baseline\""
echo "--------------------------------------------------------"
