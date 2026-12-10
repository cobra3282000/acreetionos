#!/bin/bash -e
# NOTE: -e means any command that fails (returns non-zero) will abort this
# script immediately with exit code 1, EXCEPT the pacman calls guarded by
# has_inet, which are skipped (not errored) when there's no internet.
#
##############################################################################
#
#  PostInstall is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 3 of the License, or
#  (at your discretion) any later version.
#
#  PostInstall is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
##############################################################################

 name=$(ls -1 /home)
 REAL_NAME=/home/$name

# checks for a working internet connection before running pacman commands
# so the script doesn't error out for users installing offline
has_inet() {
    ping -c 1 -W 2 archlinux.org &>/dev/null
}

# genfstab -U / > /etc/fstab

#cp /cinnamon-configs/cinnamon-stuff/bin/* /bin/
#cp /cinnamon-configs/cinnamon-stuff/usr/bin/* /usr/bin/
#cp -r /cinnamon-configs/cinnamon-stuff/usr/share/* /usr/share/

mkdir -p /home/$name/.config
mkdir -p /home/$name/.config/nemo
#mkdir -p /home/$name/.local/share/cinnamon/extensions

#cp -r /cinnamon-configs/cinnamon-stuff/extensions/* /home/$name/.local/share/cinnamon/extensions

#cp -r /cinnamon-configs/cinnamon-stuff/nemo/* /home/$name/.config/nemo

cp -r /cinnamon-configs/cinnamon-stuff/.config/* /home/$name/.config/

mkdir -p /home/$name/.config/autostart

cp -r /cinnamon-configs/dd.desktop /home/$name/.config/autostart

# customize_airootfs.sh already compiles the dconf system defaults
# (airootfs/etc/dconf/db/local.d) during the ISO build, and that compiled
# db should carry over through calamares' unpackfs — but we don't control
# that module from this repo, so recompile here too as a safety net. The
# source drop-in file is a plain shipped file either way, so this is cheap
# and idempotent.
dconf update

chown -R $name:$name /home/$name/.config
chown -R $name:$name /middle.png
#mv /middle.png /home/$USER

cp -r /cinnamon-configs/.bashrc /home/$name/.bashrc
cp -r /cinnamon-configs/.bashrc /root
cp -r /cinnamon-configs/AcreetionOS.txt /root
cp -r /cinnamon-configs/AcreetionOS.txt /home/$name/AcreetionOS.txt

mv /resolv.conf /etc/resolv.conf
chattr +i /etc/resolv.conf
chattr +i /etc/os-release

# create python fix!

#mkdir -p /usr/lib/python3.13/site-packages/six
#touch /usr/lib/python3.13/site-packages/six/__init__.py
#cp /usr/lib/python3.12/site-packages/six.py /usr/lib/python3.13/site-packages/six/six.py

# cp /archiso.conf /etc/mkinitcpio.conf.d/archiso.conf

# mkdir /home/$name/.local/share/cinnamon

# cp -r /cinnamon-configs/cinnamon-stuff/extensions /home/$name/.local/share/cinnamon/

cp /cinnamon-configs/AcreetionOS.txt /home/$name/

mkdir -p /usr/share/backgrounds
cp -r /backgrounds /usr/share/backgrounds
rm -rf /backgrounds

# chsh -s /bin/bash root

echo "Defaults pwfeedback" > /etc/sudoers.d/pwfeedback
chmod 440 /etc/sudoers.d/pwfeedback

#cp -r /cinnamon-configs/spices/* /home/$name/.config/cinnamon/spices/
cp /etc/pacman2.conf pacman.conf
cp /mkinitcpio/mkinitcpio.conf /etc/mkinitcpio.conf
# Don't copy archiso.conf - it's only for the live ISO
# cp /mkinitcpio/archiso.conf /etc/mkinitcpio.conf.d/archiso.conf
cp /cinnamon-configs/.nanorc /home/$name/.nanorc

# Create placeholder dm-initramfs.rules for archiso hook compatibility
# mkdir -p /usr/lib/initcpio/udev
# echo "# Placeholder file for archiso hook compatibility" > /usr/lib/initcpio/udev/11-dm-initramfs.rules
# echo "# dm-initramfs rules not needed since lvm2 is not included in this ISO" >> /usr/lib/initcpio/udev/11-dm-initramfs.rules

# Remove archiso config if it exists
rm -f /etc/mkinitcpio.conf.d/archiso.conf

rm -rf /mkinitcpio
rm -rf cinnamon-configs

#sudo pacman -S updater --noconfirm --overwrite '*'

chown $name:$name /home/$name/.nanorc

# copy the new pacman over full of color!

# setup new pacman with ping home
# no data is collected only perpose of seeing how many users we have no date will be sold or used!

if has_inet; then
    sudo pacman -S pacman --noconfirm --overwrite '*'
else
    echo "No internet connection detected, skipping pacman self-update."
fi

# fix lightdm issue after install

rm -rf /etc/systemd/system/display-manager.service
systemctl enable lightdm.service
systemctl daemon-reload

# updating backbrounds to work correctly setting permissions

chmod 755 /usr/share/backgrounds
find /usr/share/backgrounds -type d -exec chmod 755 {} \;
find /usr/share/backgrounds -type f -exec chmod 644 {} \;

# rm /etc/xdg/autostart/calamares.desktop

# install check for amd network fix.

if has_inet; then
    pacman -S amdnetworkfix --noconfirm
else
    echo "No internet connection detected, skipping amdnetworkfix install."
fi

# schedule initramfs regeneration for first boot via desktop autostart
touch /var/lib/mkinitcpio-firstboot-pending
printf '%%wheel ALL=(root) NOPASSWD: /usr/local/bin/firstboot-initramfs-root.sh\n' > /etc/sudoers.d/firstboot-mkinitcpio
chmod 440 /etc/sudoers.d/firstboot-mkinitcpio

exit 0

