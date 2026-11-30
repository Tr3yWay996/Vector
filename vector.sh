#!/usr/bin/bash
set -euo pipefail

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

# Let sudo read the password from the terminal, not the script's stdin.
# Reset the timestamp first, then authenticate and cache it for later commands.
sudo -k
if ! sudo -v; then
    echo "Couldn't authenticate with sudo. Run this script from a terminal." >&2
    exit 1
fi

sudo ls /root
