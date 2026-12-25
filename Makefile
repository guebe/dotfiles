# configure command used to become root: sudo or doas
SUDO := doas

help:
	@sed -ne '/@sed/!s/## //p' $(MAKEFILE_LIST) | column -tl 2

install: ## install packages
	$(SUDO) cp -R $(CURDIR)/etc/apt /etc
	$(SUDO) apt update -qq
	$(SUDO) apt install -qq avahi-daemon build-essential cifs-utils cups curl docker-compose feh firefox-esr flatpak forticlient fwupd fzf gdb-multiarch git gitk gnome-shell htop libreoffice-calc libreoffice-gnome libreoffice-writer libxft-dev libx11-dev ltrace meld nautilus network-manager-openvpn-gnome nmap onedrive opendoas openscad pandoc powershell python3-pwntools python3-pycryptodome python3-venv python3-z3 qemu-system-x86 qemu-user smbclient socat strace texlive-latex-base texlive-latex-extra tldr tshark vim-gtk3 virtualbox-7.1 virt-viewer wireshark zoxide
	flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
	flatpak install --noninteractive flathub com.prusa3d.PrusaSlicer org.ghidra_sre.Ghidra com.mikrotik.WinBox

config: ## config software
	@$(SUDO) /sbin/usermod -aG docker,lpadmin,vboxusers,wireshark $(USER)
	@for file in $(CURDIR)/bin/*; do $(SUDO) ln -sf $$file /usr/local/bin; done
	@ln -sf $(CURDIR)/home/gitconfig $(HOME)/.gitconfig
	@ln -sf $(CURDIR)/home/vimrc $(HOME)/.vimrc
	@mkdir -p $(HOME)/.vim/colors
	@ln -sf $(CURDIR)/home/eldar.vim $(HOME)/.vim/colors
	@ln -sf $(CURDIR)/home/bashrc.local $(HOME)/.bashrc.local
	@grep -qF 'bashrc.local' $(HOME)/.bashrc || echo 'source "$$HOME/.bashrc.local"' >> $(HOME)/.bashrc
	@systemctl is-active --quiet --user onedrive || (onedrive && systemctl --user --now enable onedrive)
	@nmcli connection show radagast >/dev/null 2>/dev/null || nmcli connection add type wifi con-name radagast ifname wlp0s20f3 ssid radagast wifi-sec.key-mgmt wpa-psk
	@nmcli connection show htlhl >/dev/null 2>/dev/null || nmcli connection add type wifi con-name htlhl ifname wlp0s20f3 ssid HTLHL wifi-sec.key-mgmt wpa-eap 802-1x.eap peap 802-1x.ca-cert $(HOME)/OneDrive/2324/IT/ad_ca.cer 802-1x.identity changeme 802-1x.phase2-auth mschapv2
	@lpstat -v follow_you >/dev/null 2>/dev/null || $(SUDO) /usr/sbin/lpadmin -p follow_you -E -v smb://print.htl-hl.ac.at/FollowYou -m drv:///sample.drv/generic.ppd -o media=A4 -o printer-is-shared=false

firmware: ## update firmware
	@$(SUDO) fwupdmgr refresh --force
	@$(SUDO) fwupdmgr update

.PHONY: help install config firmware
