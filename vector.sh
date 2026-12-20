#!/usr/bin/bash
#export DIALOGRC=my-V.C.T.R.rc
####### Old code, don't know if i'll re-use it in part or in full, but i keep it cuz its some logic that has been made already.... #######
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

####### WHAT IS HERE EXECUTES BEFORE ANYTHING ELSE, NOT TO LEAVE UNCOMMENTED WHEN IN DEV ENV, CUZ IM ON CACHY NOT DEB NOR UBU #######
source /etc/os-release

version_codename="$VERSION_CODENAME"
distro="$ID"

if systemd-detect-virt --container --quiet; then
    is_container=true
else
    if systemd-detect-virt --vm --quiet; then
        is_vm=true
    else
        is_baremetal=true
    fi
fi

#echo "$distro"
#if [[ "$distro" != "debian" && "$distro" != "ubuntu" ]]; then
#    echo "This is not Debian or Ubuntu, idk what to do with it, if you are not my creator, then open an issue on the script repository:https://github.com/Tr3yWay996/Vector"
#    exit
#fi
#### Checks and installs dialog if not installed already ####
if [[ $(dpkg-query -W -f='${Status}' dialog 2>/dev/null) != "install ok installed" ]]; then
    echo -e "Dialog is currently not installed and it is responssible for 99% of how i work, without, i ain't! \nSo i'm installing it right now!"
    echo "y" | apt install dialog
    echo "Finished installing dialog, i can now finally execute!"
fi
if [[ $is_vm == true ]]; then
    backtitle="You are currently running me on a Virtual Machine."
else
    if [[ $is_container == true ]]; then
        backtitle="You are currently running me inside of a container (most likely LXC)"

    else
        if [[ $is_baremetal == true ]]; then
            backtitle="You are currently running me on a Bare-Metal installation"
        fi
    fi
fi
####
dialog() {
    command dialog --keep-tite --backtitle "$backtitle" "$@"
}

user=$(whoami)
if [[ $user != "root" ]]; then
    echo "Please execute this script as root! (When doing 'curl -fsSL script-link-ending-in.sh |' instead of just writing bash, write sudo in front; like this: 'curl -fsSL script-link-ending-in.sh | sudo bash')"
    echo ""
    echo "Exiting..."
    echo "Remove the # on the actual exit on prod version of the script ofc"
    #exit
fi

####### dialog (aka settings) section of code now #######
# First things shown to the user
if dialog --title "V.C.T.R" \
    --yesno "Welcome to V.C.T.R, my homelab management script built in bash, would you like to continue ?" 10 60 </dev/tty; then
    echo "Starting V.C.T.R..."
else
    clear
    echo "Cancelled."
    exit 1
fi

# Define submenus before the main menu calls them.
post-install-actions() {
    local choice
    while true; do
        choice=$(
            dialog --title "Post install specialized actions" \
                --cancel-button "Back" \
                --menu "Choose what you wanna do:" 22 150 5 \
                "Update" "| Fully updating the system V.C.T.R is currently running on (apt update && upgrade -y)" \
                "Install packages" "| Installs a list of packages that aim to bring more quality of life on newly installed CT's & VM's" \
                "Setup SSH" "| Installs your (my) public key on the system currently running V.C.T.R, (on the root user, ofc, otherwise where's the fun?!)" \
                "Install docker" "| Installs docker and what it needs" \
                "Install tailscale" "| Installs tailscale plus adds it to your (my) tailnet, idk how but i'll find out..." \
                "Debug_var_print" "| Printing variables, or in this case, booleans live in the code" \
                3>&1 1>&2 2>&3 </dev/tty
        ) || return 0
        echo "test²"
        case "$choice" in

        Update)
            if dialog --title "Post install specialized actions" \
                --yesno "This will run \n\n##########################################\napt-get update && apt-get upgrade -y'\n##########################################\n\nDo you confirm execution ?" 12 50 </dev/tty; then
                {
                    apt-get update && apt-get upgrade -y
                } 2>&1 | dialog \
                    --title "Updating system" \
                    --programbox "wow, live output :3" 80 150
            else
                dialog --msgbox "Okay, deleting system32..." 10 30
            fi
            ;;

        "Install packages")
        #Old in-place archived logic code
            # install_packages=true
            # out=$(dialog --notags --checklist "       Choose packages to install" 12 40 0 \
            #     fish "fish" on \
            #     tree "tree" on \
            #     ncdu "ncdu" on \
            #     btop "btop" on \
            #     lolcat "lolcat" off \
            #     3>&1 1>&2 2>&3 </dev/tty) || continue

            # selected_packages=()
            # if [[ -n "$out" ]]; then
            #     mapfile -t selected_packages <<<"$out"
            # fi
            # #printf 'RAW: [%s]\n' "$out"
            # dialog --msgbox "     Choice logged" 10 35
            # choosen_packges=$(echo "$out")
            dialog --msgbox "Please write in the list of packages you want me to install, in the next prompt, write the name without typo so i can find them without issues thanks!" 12 55
            packages_list=$(dialog --output-fd 3 --title "V.C.T.R" \
                    --inputbox "Enter the packages, by name, separated by a space." 14 55 \
                    3>&1 1>/dev/tty </dev/tty) || continue;
            if dialog --yesno "Okay, received, you want me to install the following packages:\n\n$packages_list\n\nIs that correct ?" 15 55 </dev/tty; then
                {
                    echo -e "Okay, i'll start the installation in 5 seconds now!"
                    sleep 5
                    # shellcheck disable=SC2086
                    apt-get install -y $packages_list
                    echo -e "\n\nInstallation finished, hopefully successfully too!"
                } 2>&1 | dialog \
                --title "Installing your packages for you!" \
                --programbox "Live output, wow :3" 80 150
            else
                dialog --msgbox "Operation cancelled, you will explode :3" 5 55
            fi
            ;;

        "Setup SSH")
            pubkey=$(curl https://github.com/Tr3yWay996.keys)
            if dialog --title "V.C.T.R" \
                --yesno "I'm about to install the following ssh public key: \n[  $pubkey  ] \n\nto /root/.ssh/authorized_keys, we good on that ?\n\nElse you can choose a custom pubkey with 'No', redo 'No' to exit" 14 55 </dev/tty; then
                mkdir -p /root/.ssh && chmod 700 /root/.ssh && echo "$pubkey" >>/root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
            else
                if custom_pub_key=$(dialog --output-fd 3 --title "V.C.T.R" \
                    --inputbox "Enter your custom ssh pubkey to install" 14 55 \
                    3>&1 1>/dev/tty </dev/tty); then
                    mkdir -p /root/.ssh && chmod 700 /root/.ssh && echo "$custom_pub_key" >>/root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
                    dialog --msgbox "Succesfully added the following public key to your root user auth_keys file: $custom_pub_key" 20 55
                else
                    dialog --msgbox "Cancelled ssh key installation!" 10 55
                fi
            fi
            ;;

        "Install tailscale")
            if dialog --title "V.C.T.R" \
                --yesno "You are about to allow me to install tailscale, do you confirm ?" 7 55 </dev/tty; then

                {
                    curl -fsSL https://tailscale.com/install.sh | sh
                } 2>&1 | dialog \
                    --title "Installing tailscale" \
                    --programbox "wow, live output :3" 80 150

                dialog --msgbox "Tailscale is now succesfully installed, finalizing, please wait..." 10 55
                dev_net_tun=$(file /dev/net/tun)
                if [[ $dev_net_tun == "/dev/net/tun: character special (10/200)" ]]; then
                    tun_setup=true
                fi
                if [[ $tun_setup != true ]]; then
                    dialog --msgbox "Be careful, you haven't setup /dev/net/tun on that CT / VM and you need this to actually be able to use Tailscale, or any things that makes and manages virtual network interfaces for the mater.. so if tailscale complains about tailscaled not running and that you can't start it, that's why, not from me! Otherwise it is installed." 11 55
                fi
            else
                dialog --msgbox "Operation cancelled, you will explode :3" 5 55
                continue
            fi

            ;;

        "Install docker")
            if dialog --title "V.C.T.R" \
                --yesno "You are about to allow me to install docker, do you confirm ?" 7 55 </dev/tty; then
                if [[ $is_container == true ]]; then
                    if ! unshare --mount --pid --fork --mount-proc true 2>/dev/null; then
                        nesting_not_setup=true
                    fi
                    if [[ $nesting_not_setup == true ]]; then
                        dialog --msgbox "Nesting is currently unavailable in this LXC, which means Docker won't work, so i cannot install it" 10 55
                        continue
                    fi
                fi
                if [[ $is_container != true ]]; then
                    dialog --msgbox "I'm not being ran on an LXC / CT, so you are good to go and continue yay!" 10 55
                fi
                case "$ID:$VERSION_CODENAME" in
                debian:trixie | debian:bookworm | \
                    ubuntu:stonking | ubuntu:resolute | ubuntu:noble | ubuntu:jammy)
                    message="I've detected that you're currently running me on $PRETTY_NAME, so I'm gonna adapt to it when installing."
                    docker_supported=true
                    ;;
                *)
                    message="I've detected that you're running me on $PRETTY_NAME.\n\nUnfortunately, V.C.T.R does not support installing Docker on this release!"
                    docker_supported=false
                    ;;
                esac

                if [[ $docker_supported == "true" ]]; then
                    dialog --title "Docker Installation" --msgbox "$message\n\nI will now actually make what's needed to install it!" 10 65
                    sleep 5s
                    {
                        echo "Adding docker's gpg key..."
                        apt-get update
                        apt-get install -y ca-certificates
                        install -m 0755 -d /etc/apt/keyrings
                        curl -fsSL "https://download.docker.com/linux/${distro}/gpg" \
                            -o /etc/apt/keyrings/docker.asc
                        chmod a+r /etc/apt/keyrings/docker.asc

                        echo "\nNow adding the actual APT repo for docker..."

                        printf '%s\n' \
                            "Types: deb" \
                            "URIs: https://download.docker.com/linux/${distro}" \
                            "Suites: ${version_codename}" \
                            "Components: stable" \
                            "Architectures: $(dpkg --print-architecture)" \
                            "Signed-By: /etc/apt/keyrings/docker.asc" \
                            >/etc/apt/sources.list.d/docker.sources

                        echo "\nNow i will finally be able to install docker from the APT tool:"
                        apt-get update && apt-get install -y \
                            docker-ce docker-ce-cli containerd.io \
                            docker-buildx-plugin docker-compose-plugin
                    } 2>&1 | dialog \
                        --title "Installing docker" \
                        --programbox "Docker instalation process live output:" 80 150
                fi
            else
                dialog --msgbox "Operation cancelled, you will explode :3" 5 55
            fi
            ;;

        "Debug_var_print")
            dialog --msgbox "sys_update = $sys_update \ninstall_packages = $install_packages \ncustom_pub_key = $custom_pub_key \npubkey = $pubkey \nchoosen_packges = $choosen_packges" 10 85 </dev/tty
            ;;

        esac
    done
}
sys-mng-actions-vm() {
    local choice
    while true; do
        choice=$(
            dialog --title "General system management actions" \
                --cancel-button "Back" \
                --menu "Choose what you wanna do:" 22 150 5 \
                "Expand" "| For when you have expanded your VM drive, this will allow you to apply the change to the internal disk!" \
                "Install guest agent" "| In case you would want to install the QEMU Guest Agent on your virtual machine"\
            3>&1 1>&2 2>&3 </dev/tty
        ) || return 0
        echo "test²"
        case "$choice" in

        Expand)
            if dialog --title "V.C.T.R" \
            --yesno "This option should only be used if you have expanded the guest disk on proxmox and want to apply it on the guest itself now." 12 55 </dev/tty; then
                dialog --msgbox "Coming soon" 5 55
            fi
            ;;
        "Install guest agent")
            qemu_agent_test_output=$(
                test -e /dev/virtio-ports/org.qemu.guest_agent.0
                echo $?
            )
            if [[ $qemu_agent_test_output == "1" ]]; then
                dialog --msgbox "First you need to enable the option in proxmox, otherwise you won't be able to actually use the guest agent even if i can install it i won't be able to start it, hence i'll fail at my task, and i hate failures! :3" 9 55
            else
                if [[ $qemu_agent_test_output == 0 ]]; then
                    if dialog --title "V.C.T.R" \
                        --yesno "You are about to allow me to install, start, and to finish, enable the qemu-guest-agent, do you confirm ?" 9 55 </dev/tty; then
                        {
                            apt-get update && apt-get install -y qemu-guest-agent
                            echo "Waiting 5 seconds to be sure..."
                            sleep 5
                            echo "Starting the guest agent now..."
                            systemctl start qemu-guest-agent
                            sleep 5
                            echo "Waiting 5 seconds to be sure..."
                            echo "Now enabling the guest agent to autostart permanently..."
                            systemctl enable qemu-guest-agent
                            echo "Task finished!"
                        } 2>&1 | dialog \
                            --title "Installing qemu-guest-agent, please wait..." \
                            --programbox "Wow, live output :3" 80 150
                    fi
                fi
            fi
            ;;
        esac
    done
}
sys-mng-actions-ct() {
    local choice
    while true; do
        choice=$(
            dialog --title "General system management actions" \
                --cancel-button "Back" \
                --menu "Choose what you wanna do:" 22 150 5 \
                "Trim" "| For when you wanna trim back the container unused disk from what it actually uses." \
                3>&1 1>&2 2>&3 </dev/tty
        ) || return 0
        echo "test²"
        case "$choice" in

        Trim)
            dialog --msgbox "Does nothing but for containers" 10 55
            ;;
        esac
    done

}
sys-mng-actions-metal() {
    local choice
    while true; do
        choice=$(
            dialog --title "General system management actions" \
                --cancel-button "Back" \
                --menu "Choose what you wanna do:" 22 150 5 \
                "No idea" "| Idk, something prob to put here in the future" \
                3>&1 1>&2 2>&3 </dev/tty
        ) || return 0
        echo "test²"
        case "$choice" in

        "No idea")
            dialog --msgbox "Does nothing [Ultimate Bare-Metal Edition]" 10 55
            ;;
        esac
    done

}
# Main menu, at the end cuz it calls other parts of the script that needs to be registered BEFORE this one runs
while true; do
    choice=$(dialog --title "V.C.T.R" \
        --cancel-button "Exit" \
        --menu "What do you want to do?" 15 60 3 \
        "1" "| Post install specialized actions" \
        "2" "| General system management actions" \
        "9" "| About VECTR" \
        3>&1 1>&2 2>&3 </dev/tty) || break
    case "$choice" in
    1)
        post-install-actions
        ;;
    2)
        if [[ $is_container == true ]]; then
            sys-mng-actions-ct
        else
            if [[ $is_vm == true ]]; then
                sys-mng-actions-vm
            else
                if [[ $is_baremetal == true ]]; then
                    sys-mng-actions-metal
                fi
            fi
        fi

        ;;
    9)
        dialog --msgbox "VECTR, (or also named V.C.T.R for coolness factor) is the bash project that i've started for the YSWS hackclub event called Bashed, so if you find this script outside of my Bashed project page, well done, you have succesfully found an artifact of my participation to the Bashed event! Apart from that, you can explore and use this script as normal." 15 65 </dev/tty
        ;;
    esac
done
#20/12/2026 18:41: 06
#Don't listen to old me, i was crazy back then, the real "execution zone" is up here in the dialog program-boxes..smh
#↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓↓
####### Actual execution zone down here (where the real shit happen, even if you could technically make it in the dialog parts) #######
####
# if ((${#selected_packages[@]} > 0)); then
#     echo "Installing the following selected packages:"
#     printf ' %s\n' "${selected_packages[@]}"
#     echo "Sim: apt install ${selected_packages[*]}"
#     # As silly as this might seem, apt does support putting package names in quotes like
#     # this: apt install "fish" "tree" "ncdu" "btop" so in the end it doesn't do any erors
# else
#     echo "No packages selected for install, installing nothing (did you really just unselect the by default selected packages ? Right.)"
# fi
####
