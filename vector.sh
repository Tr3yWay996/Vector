#!/usr/bin/bash
set -euo

var=5
echo "test + other shit"
echo $var
os_release=$(cat /etc/os-release)
distro=$(echo "$os_release" | grep -oP '(?<=^ID=).+' | tr -d '"')
echo $distro
if [[ "$distro" != "debian" && "$distro" != "ubuntu" ]]; then
    echo "This is not Debian or Ubuntu, idk what to do with it, if you are not my creator, then open an issue on the script repository:https://github.com/Tr3yWay996/Vector"
    exit
fi

echo "Running apt upgrade and apt update to update the packages mirrors and "
read -s -p "[sudo] password for $(whoami): " pass
echo

echo "$pass" | sudo -S ls /root