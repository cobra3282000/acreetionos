# Scoped to desktop/background only: everything else in org/cinnamon is
# baked in as a dconf system default (see /etc/dconf/db/local.d) so it's
# already correct when the panel first starts, instead of being live-reloaded
# here and racing the running panel/applets. Ported from acreetionos-xlibre PR #2.
dconf load /org/cinnamon/desktop/background/ < /cinnamon.dconf
dconf load /org/gnome/terminal/ < /terminal-settings

cp /usr/bin/pacman2 /usr/bin/pacman

rm $HOME/.config/autostart/dd.desktop
cp /cinnamon-configs/.bashrc /root

