#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# Enable and install OpenH264 first, to help Firefox get installed.
#dnf5 config-manager setopt fedora-cisco-openh264.enabled=1
#dnf5 install -y gstreamer1-plugin-openh264 mozilla-openh264

# this installs a package from fedora repos
dnf5 install -y \
     abook \
     alacritty \
     alot \
     arc-kde \
     aspell \
     aspell-da \
     aspell-en \
     bat \
     calcurse \
     chezmoi \
     chicken \
     chicken-libs \
     chromium \
     clisp \
     dictd \
     dictd-server \
     direnv \
     dnscrypt-proxy \
     duff \
     editorconfig \
     elisa-player \
     emacs \
     emacs-notmuch \
     fawltydeps+uv \
     fd-find \
     flac \
     flac-devel \
     foot \
     foot-terminfo \
     francis \
     helix \
     helix-parsers \
     helix-themes \
     htop \
     iotop-c \
     isync \
     kalk \
     kitty \
     kitty-doc \
     kitty-kitten \
     kitty-shell-integration \
     kitty-terminfo \
     lbdb \
     lftp \
     lftp-scripts \
     lowdown \
     lynx \
     materia-kde \
     mpv \
     multimarkdown \
     mupdf \
     mutt \
     netcat \
     nmap \
     ps_mem \
     qalculate \
     qalculate-qt \
     recode \
     restic \
     rlwrap \
     sbcl \
     senpai \
     ShellCheck \
     signify \
     ssmtp \
     syncthing \
     syncthing-tools \
     tig \
     tree-sitter-cli \
     uv \
     vdirsyncer \
     vdirsyncer-doc \
     waynergy-kde \
     w3m \
     wlopm \
     zig \
     zig-doc \
     zig-libs \
     zoxide \
     zsh \
     zsh-autosuggestions \
     zsh-html \
     zsh-syntax-highlighting

dnf5 -y copr enable xc-34/ChiPass
dnf5 -y install ChiPass
# Disable COPRs so they don't end up enabled on the final image.
dnf5 -y copr disable xc-34/ChiPass

# Debug.
printf '\nDEBUG DEBUG DEBUG DEBUG\n'
printf 'whoami: %s\n' "$(whoami)"
printf 'id    : %s\n' "$(id)"
printf 'pwd   : %s\n' "$(pwd)"
printf 'Environment:\n%s\n' "$(env | sort)"
printf 'DEBUG DEBUG DEBUG DEBUG\n\n'

# Install Firefox according to https://support.mozilla.org/en-US/kb/install-firefox-linux
mkdir -p ~/firefox-install && cd ~/firefox-install
curl --proto '=https' --tlsv1.2 -sSf -O 'https://linux.firefox.com/install-firefox.sh{,.asc}'
#gpg --homedir . --no-default-keyring --keyring ./mozilla-release.gpg --keyserver hkps://keys.openpgp.org --recv-keys 14F26682D0916CDD81E37B6D61B7B526D98F0353
gpg --keyserver hkps://keys.openpgp.org --recv-keys 14F26682D0916CDD81E37B6D61B7B526D98F0353
#gpgv --keyring ./mozilla-release.gpg install-firefox.sh.asc install-firefox.sh
gpgv install-firefox.sh.asc install-firefox.sh
/bin/sh ./install-firefox.sh --yes
cd -
rm -rf ~/firefox-install

systemctl enable dictd
systemctl enable dnscrypt-proxy.service
systemctl enable podman.socket

# Set up system auth for the BitWarden app installed from flatpak.
# See: https://bitwarden.com/help/biometrics/#tab-linux-2vCWb5iFg4OqKS0B2xXpqW
# Works without the chcon(1) call, which fails during build. Lucky.
curl -o /usr/share/polkit-1/actions/com.bitwarden.Bitwarden.policy https://raw.githubusercontent.com/bitwarden/clients/main/apps/desktop/resources/com.bitwarden.desktop.policy
chown root:root /usr/share/polkit-1/actions/com.bitwarden.Bitwarden.policy
