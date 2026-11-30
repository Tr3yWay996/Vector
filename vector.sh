#!/usr/bin/bash
echo "test + other shit"
os_release=$(cat /etc/os-release)
distro=$(echo "$os_release" | grep -oP '(?<=^ID=).+' | tr -d '"')
echo "$distro"

if [[ "$distro" != "debian" && "$distro" != "ubuntu" ]]; then
    echo "This is not Debian or Ubuntu, idk what to do with it, if you are not my creator, then open an issue on the script repository:https://github.com/Tr3yWay996/Vector"
    #exit
fi


# Get the user to know if its root or not, if not, then it's not right
user=$(whoami)
if [[ $user != "root" ]]; then
    echo "Please execute this script as root! (When doing 'curl -fsSL script-link-ending-in.sh |' instead of just writing bash, write sudo in front; like this: 'curl -fsSL script-link-ending-in.sh | sudo bash')"
    echo ""
    echo "Exiting..."
    exit
fi


# Installs system packages update as well as the mirrors list after checking that sudo was there, else it installs sudo first
sudo_installed=$(dpkg -l | grep -io "sudo")
if [[ $sudo_installed != "sudo" ]]; then
    echo "sudo not installed, can't proceed without it, so i'm installing it first!"
    echo "sim: apt install sudo"
else
    echo "Sudo is installed, great i'm updating the system now."
    echo "sim: sudo apt update && sudo apt upgrade -y"
    echo "sim: sudo apt install btop fish tree"
fi


# Other bash segment goes here
