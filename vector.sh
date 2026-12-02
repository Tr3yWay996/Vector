#!/usr/bin/bash
# user=$(whoami)
#     if [[ $user != "root" ]]; then
#         echo "Please execute this script as root! (When doing 'curl -fsSL script-link-ending-in.sh |' instead of just writing bash, write sudo in front; like this: 'curl -fsSL script-link-ending-in.sh | sudo bash')"
#         echo ""
#         echo "Exiting..."
#         exit
#     fi

# while true; do
#     read -rp "Choice: " choice
#     case "$choice" in
#         1) echo "Mounting…" ;;
#         2) echo "Unmounting…" ;;
#         3) break ;;
#         *) echo "Invalid – try 1, 2 or 3" ;;

#         os_release=$(cat /etc/os-release)
#         distro=$(echo "$os_release" | grep -oP '(?<=^ID=).+' | tr -d '"')
#         echo "$distro"

#         if [[ "$distro" != "debian" && "$distro" != "ubuntu" ]]; then
#             echo "This is not Debian or Ubuntu, idk what to do with it, if you are not my creator, then open an issue on the script repository:https://github.com/Tr3yWay996/Vector"
#             #exit
#         fi

#         # Get the user to know if its root or not, if not, then it's not right

#         # Installs system packages update as well as the mirrors list after checking that sudo was there, else it installs sudo first
#         sudo_installed=$(dpkg -l | grep -io "sudo")
#         if [[ $sudo_installed != "sudo" ]]; then
#             echo "sudo not installed, can't proceed without it, so i'm installing it first!"
#             apt install sudo
#         else
#             echo "Sudo is installed, great i'm updating the system now."
#             sudo apt update && sudo apt upgrade -y
#             sudo apt install btop fish tree
#         fi

#         # Other bash segment goes here
#     esac
# done

# First thigns shown to the uszr
if whiptail --title "V.E.C.T.R" \
    --yesno "Welcome to VECTR, my unified sysadmin colab toolsuit built in bash, would you like to continue ?" 10 60 </dev/tty; then
    echo "Starting V.E.C.T.R..."
else
    clear
    echo "Cancelled."
    exit 0
fi

# Define submenus before the main menu calls them.
action_menu() {
    local choice
    while true; do
        choice=$(whiptail --title "Tools" \
            --cancel-button "Back" \
            --menu "Choose a tool:" 22 120 5 \
            "Update" "| Fully updating the system the script is currently running on (apt update && upgrade -y)" \
            "Name with spaces test" "| Test the menu with spaces" \
            "Var print test" "| Printing variables, or in this case, booleans live in the code" \
            "" ""\
            "Enter super duper password" "| To set the password that i'll be using the run shi like sudo." \
            3>&1 1>&2 2>&3 </dev/tty) || return 0

        case "$choice" in
        Update)
            sys_update=true
            whiptail --msgbox "System update task selected!" 10 50 </dev/tty
            ;;
        "Name with spaces test")
            whiptail --msgbox "tree selected!" 10 50 </dev/tty
            ;;
        "Var print test")
            whiptail --msgbox "sys_update value is: $sys_update \n super_duper_password value is: $super_duper_password" 10 50 </dev/tty
            ;;
        "Enter super duper password")
            super_duper_password=$(whiptail --passwordbox "Enter password:" 10 60 \
                3>&1 1>&2 2>&3 </dev/tty) || return 0
            ;;
        esac
    done
}
# Main menu, at the end cuz it calls other parts of the script that needs to be registered BEFORE this one runs
while true; do
    choice=$(whiptail --title "V.E.C.T.R" \
        --cancel-button "Exit" \
        --menu "What do you want to do?" 15 60 3 \
        "tools" "Tools submenu" \
        "about" "About VECTR" \
        3>&1 1>&2 2>&3 </dev/tty) || break

    case "$choice" in
    tools)
        action_menu
        ;;
    about)
        whiptail --msgbox "My homelab admin toolkit." 10 50 </dev/tty
        ;;
    esac
done

echo "Configuration GUI exited, your preferences has been saved for the current run, in case you wanna re-see them or didn't read them while in the whiptail GUI:"
echo "Var sys_update status is: $sys_update"
echo "The super_safe_password is: $super_duper_password"
