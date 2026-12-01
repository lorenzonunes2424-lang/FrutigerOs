#!/bin/bash
# =====================================================================
#  AERO RED OS - Debian 13 (trixie) + XFCE + Plank (dock flutuante)
#  Tema Frutiger Aero vermelho, Firefox, Wi-Fi, Bluetooth,
#  loja de apps (GNOME Software + Flathub) e instalador (Calamares).
#
#  Rode num Debian/Ubuntu (pode ser VM) com ~15 GB livres e internet:
#     chmod +x build-aero-red.sh && sudo ./build-aero-red.sh
#  Resultado: ~/aero-red/aero-red-amd64.iso
# =====================================================================
set -e
[ "$EUID" -ne 0 ] && { echo "Rode com sudo."; exit 1; }

apt-get update
apt-get install -y live-build debootstrap squashfs-tools xorriso \
    grub-pc-bin grub-efi-amd64-bin mtools dosfstools

BUILD="${SUDO_USER:+/home/$SUDO_USER}/aero-red"
BUILD="${BUILD:-/root/aero-red}"
mkdir -p "$BUILD" && cd "$BUILD"
lb clean --purge 2>/dev/null || true

lb config \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer none \
  --binary-images iso-hybrid \
  --iso-volume "AERO_RED" \
  --iso-application "Aero Red OS" \
  --iso-publisher "Aero Red" \
  --memtest none \
  --bootappend-live "boot=live components quiet splash locales=pt_BR.UTF-8 keyboard-layouts=br timezone=America/Sao_Paulo username=aero"

# ---------------------------------------------------------------------
# PACOTES
# ---------------------------------------------------------------------
mkdir -p config/package-lists
cat > config/package-lists/aero.list.chroot <<'EOF'
# Sistema / desktop
xfce4
xfce4-terminal
xfce4-whiskermenu-plugin
xfce4-pulseaudio-plugin
xfce4-power-manager
thunar
lightdm
lightdm-gtk-greeter
plank
greybird-gtk-theme
papirus-icon-theme
fonts-noto
fonts-dejavu
dbus-x11
# Navegador
firefox-esr
firefox-esr-l10n-pt-br
# Wi-Fi
network-manager
network-manager-gnome
wpasupplicant
wireless-tools
rfkill
iw
firmware-iwlwifi
firmware-realtek
firmware-atheros
firmware-brcm80211
firmware-misc-nonfree
firmware-linux
firmware-amd-graphics
firmware-intel-graphics
# Bluetooth
bluez
blueman
bluez-firmware
firmware-intel-misc
# Som
pipewire
pipewire-pulse
wireplumber
pavucontrol
# Loja de apps
flatpak
gnome-software
gnome-software-plugin-flatpak
# Instalador
calamares
calamares-settings-debian
# Utilitários
live-boot
live-config
locales
console-setup
sudo
gvfs
gvfs-backends
file-roller
mousepad
ristretto
eject
EOF

# ---------------------------------------------------------------------
# WALLPAPER AERO VERMELHO (SVG gerado)
# ---------------------------------------------------------------------
mkdir -p config/includes.chroot/usr/share/backgrounds/aero
cat > config/includes.chroot/usr/share/backgrounds/aero/aero-red.svg <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1920 1080" width="1920" height="1080">
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ff8a80"/>
      <stop offset="0.45" stop-color="#e53935"/>
      <stop offset="1" stop-color="#5d0a0a"/>
    </linearGradient>
    <radialGradient id="glow" cx="0.3" cy="0.2" r="0.7">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.75"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="bubble" cx="0.35" cy="0.3" r="0.8">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.9"/>
      <stop offset="0.5" stop-color="#ff9e9e" stop-opacity="0.25"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0.08"/>
    </radialGradient>
    <linearGradient id="hill" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ff5252"/>
      <stop offset="1" stop-color="#8e0000"/>
    </linearGradient>
    <filter id="blur"><feGaussianBlur stdDeviation="30"/></filter>
  </defs>
  <rect width="1920" height="1080" fill="url(#sky)"/>
  <rect width="1920" height="1080" fill="url(#glow)"/>
  <ellipse cx="1500" cy="250" rx="420" ry="120" fill="#fff" opacity="0.18" filter="url(#blur)"/>
  <ellipse cx="500" cy="500" rx="500" ry="90" fill="#fff" opacity="0.12" filter="url(#blur)"/>
  <path d="M0 800 Q 480 640 960 760 T 1920 700 L1920 1080 L0 1080Z" fill="url(#hill)" opacity="0.85"/>
  <path d="M0 900 Q 600 780 1200 880 T 1920 830 L1920 1080 L0 1080Z" fill="#b71c1c" opacity="0.9"/>
  <path d="M-100 300 Q 600 100 1300 420 T 2100 250" stroke="#fff" stroke-opacity="0.35" stroke-width="40" fill="none" filter="url(#blur)"/>
  <g stroke="#fff" stroke-opacity="0.6" stroke-width="2" fill="url(#bubble)">
    <circle cx="300" cy="260" r="90"/><circle cx="520" cy="420" r="45"/>
    <circle cx="1450" cy="200" r="120"/><circle cx="1700" cy="480" r="60"/>
    <circle cx="900" cy="170" r="35"/><circle cx="1150" cy="560" r="80"/>
    <circle cx="150" cy="620" r="55"/><circle cx="1780" cy="130" r="40"/>
    <circle cx="700" cy="620" r="28"/><circle cx="1320" cy="700" r="22"/>
  </g>
</svg>
EOF

# ---------------------------------------------------------------------
# TEMA GTK "AeroRed" (herda do Greybird e aplica vidro vermelho)
# ---------------------------------------------------------------------
T=config/includes.chroot/usr/share/themes/AeroRed
mkdir -p $T/gtk-3.0
cat > $T/index.theme <<'EOF'
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=AeroRed
Comment=Frutiger Aero vermelho
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=AeroRed
MetacityTheme=Greybird
IconTheme=Papirus
EOF
cat > $T/gtk-3.0/gtk.css <<'EOF'
@import url("/usr/share/themes/Greybird/gtk-3.0/gtk.css");

@define-color theme_selected_bg_color #d32f2f;
@define-color selected_bg_color #d32f2f;

/* Botoes de vidro (gloss) */
button {
  background-image: linear-gradient(to bottom, #ffffff 0%, #ffd9d9 48%, #ff8a8a 52%, #e53935 100%);
  border: 1px solid #8e0000;
  border-radius: 10px;
  color: #3b0000;
  text-shadow: 0 1px rgba(255,255,255,0.6);
  box-shadow: inset 0 1px rgba(255,255,255,0.9), 0 2px 4px rgba(90,0,0,0.35);
}
button:hover {
  background-image: linear-gradient(to bottom, #ffffff 0%, #ffe6e6 48%, #ff9e9e 52%, #ff5252 100%);
}
button:active, button:checked {
  background-image: linear-gradient(to bottom, #e53935, #b71c1c);
  color: #fff;
  text-shadow: none;
}
button.suggested-action, button.default {
  background-image: linear-gradient(to bottom, #ff9e9e 0%, #ff5252 48%, #c62828 52%, #8e0000 100%);
  color: #fff;
}

/* Barras de titulo / headerbars com brilho */
headerbar, .titlebar {
  background-image: linear-gradient(to bottom, rgba(255,255,255,0.75) 0%, rgba(255,150,150,0.85) 50%, rgba(211,47,47,0.95) 51%, rgba(150,10,10,0.98) 100%);
  border-bottom: 1px solid #5d0a0a;
  color: #fff;
  text-shadow: 0 1px 2px rgba(0,0,0,0.6);
  border-radius: 10px 10px 0 0;
}

/* Progress bar e switches */
progressbar progress, scale highlight {
  background-image: linear-gradient(to bottom, #ffb3b3, #ff3b3b 50%, #b71c1c);
  border-radius: 8px;
}
entry { border-radius: 8px; border: 1px solid #b71c1c; }
menu, .menu, popover { border-radius: 10px; }
selection, *:selected { background-color: #d32f2f; color: #fff; }
EOF

# ---------------------------------------------------------------------
# CONFIG PADRAO DO USUARIO (/etc/skel => vale no live E no instalado)
# ---------------------------------------------------------------------
S=config/includes.chroot/etc/skel
mkdir -p $S/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p $S/.config/plank/dock1/launchers
mkdir -p $S/.config/autostart

cat > $S/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="AeroRed"/>
    <property name="IconThemeName" type="string" value="Papirus"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="FontName" type="string" value="Noto Sans 10"/>
  </property>
</channel>
EOF

cat > $S/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Greybird"/>
    <property name="use_compositing" type="bool" value="true"/>
    <property name="frame_opacity" type="int" value="90"/>
    <property name="popup_opacity" type="int" value="95"/>
    <property name="show_dock_shadow" type="bool" value="true"/>
    <property name="show_frame_shadow" type="bool" value="true"/>
    <property name="shadow_opacity" type="int" value="70"/>
  </property>
</channel>
EOF

# Wallpaper (varios nomes comuns de monitor)
{
echo '<?xml version="1.0" encoding="UTF-8"?>'
echo '<channel name="xfce4-desktop" version="1.0">'
echo '  <property name="backdrop" type="empty"><property name="screen0" type="empty">'
for m in monitor0 monitorVirtual-1 monitoreDP-1 monitoreDP1 monitorHDMI-1 monitorDP-1 monitorVGA-1 monitorLVDS-1; do
cat <<EOF2
    <property name="$m" type="empty"><property name="workspace0" type="empty">
      <property name="last-image" type="string" value="/usr/share/backgrounds/aero/aero-red.svg"/>
      <property name="image-style" type="int" value="5"/>
    </property></property>
EOF2
done
echo '  </property></property>'
echo '</channel>'
} > $S/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml

# Plank (dock flutuante) + launchers
cat > $S/.config/autostart/plank.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Plank
Exec=plank
X-GNOME-Autostart-enabled=true
EOF
i=0
for app in firefox-esr thunar org.gnome.Software xfce4-terminal calamares blueman-manager; do
  i=$((i+1))
  f=$(printf "%s/.config/plank/dock1/launchers/%02d-%s.dockitem" "$S" $i "$app")
  printf '[PlankDockItemPreferences]\nLauncher=file:///usr/share/applications/%s.desktop\n' "$app" > "$f"
done

# ---------------------------------------------------------------------
# HOOK: Flathub, nome do sistema, tema do login, tweaks
# ---------------------------------------------------------------------
mkdir -p config/hooks/live
cat > config/hooks/live/0100-aero.hook.chroot <<'EOF'
#!/bin/bash
set +e
# Loja: Flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# Identidade do sistema
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Aero Red OS (Debian)"/' /etc/os-release
echo "aero-red" > /etc/hostname

# Tela de login com wallpaper vermelho
mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
cat > /etc/lightdm/lightdm-gtk-greeter.conf.d/50-aero.conf <<EOT
[greeter]
background=/usr/share/backgrounds/aero/aero-red.svg
theme-name=AeroRed
icon-theme-name=Papirus
EOT

# Bluetooth e Wi-Fi ativos
systemctl enable bluetooth NetworkManager lightdm 2>/dev/null

# Locale pt_BR
sed -i 's/^# *pt_BR.UTF-8/pt_BR.UTF-8/' /etc/locale.gen
locale-gen
update-locale LANG=pt_BR.UTF-8
EOF
chmod +x config/hooks/live/0100-aero.hook.chroot

# ---------------------------------------------------------------------
# BUILD
# ---------------------------------------------------------------------
lb build 2>&1 | tee build.log
ISO=$(ls *.iso 2>/dev/null | head -n1)
[ -n "$ISO" ] && mv "$ISO" aero-red-amd64.iso
[ -n "$SUDO_USER" ] && chown -R "$SUDO_USER":"$SUDO_USER" "$BUILD"
echo
echo "==> ISO pronto: $BUILD/aero-red-amd64.iso"
