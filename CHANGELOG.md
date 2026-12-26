# Changelog

All notable changes to the Hardened Ubuntu project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## v0.5

- Enterprise features: working Ansible integration, local mirror installation and install templates
- Installer produces a fully networked system with a running SSH server, ready to be managed by Ansible without any manual reboot
- Three supported installation modes: Ansible installation, local mirror installation and direct internet installation

### Added

#### Ansible Integration

- Added `/ansible` with `ansible.cfg`, an example `inventory/inventory.yml` and the playbooks `site.yml` (full run), `site_offline.yml` (without Firefox), `network.yml` (network and WiFi only) and `nextdns.yml` (NextDNS only).
- Added role `hardened_ubuntu_base`: base hardening (sysctl, limits, kernel module blacklist, services, D-Bus, package install / removal, APT mirrors, `custom-security` service).
- Added role `hardened_ubuntu_wait_baseinstall`: waits for the node to become reachable (`wait_for_connection`) and for `/opt/hardening/installer-step4.done`, gathers facts and records `baseinstall_success` / `baseinstall_failed` as `INSTALL_STATUS` in the inventory.
- Added `ansible/python/update-ansible-host-status.py`: updates `INSTALL_STATUS` of a host in the YAML inventory.
- Added management roles: `manage_hostname`, `manage_kernel_modules`, `manage_users`, `manage_chrony`, `manage_grub`, `manage_network`, `manage_wifi`, `manage_nextdns` and `manage_firefox_esr`.

#### Install Templates

- Added `/config` with per-host install templates (`workstation1`, `workstation2`), each providing `config.sh`, `apt-install-user.sh` and `ssh-keys/`.
- Added `config/enable-config.sh`: selects a template by ID and copies its `config.sh`, `apt-install-user.sh` and SSH keys into `/installer`.
- Added `config/autoinstall-config.sh`: generates `autoinstall/grub-autoinstall-entry.cfg` from the new `grub-autoinstall-entry.cfg.tpl` using `INSTALLER_GRUB_CMDLINE` and `INSTALLER_BE_QUIET`, enabling different template-specific ISO configurations.

#### Installer

- Added `ANSIBLE_INSTALL` configuration switch, enabling the Ansible installation mode.
- Added `installer-step2-ansible.sh`: installs and enables `openssh-server` with passwordless (public-key-only) root login.
- Added `deploy-ssh-keys.sh` and the `DEPLOY_SSH_KEYS` configuration parameter: deploys public SSH keys to the `authorized_keys` of the listed users.
- Added `wait-mirror.sh`: installer steps wait until the mirror is reachable before continuing.
- Added `prepare-reboot.sh`: schedules the next installer step via an `@reboot` cron job, selecting the step by installation mode.
- Added `installer-step4-internet.sh` and `.done` marker files for each installer step.

#### Local Mirror Installation

- Added `MIRROR_SECURITY_ADDRESS` configuration parameter; `patch-ubuntu-mirrors-https.sh` replaces the default `security.ubuntu.com` URL with it.
- Local mirrors can be configured (non-HTTPS) via the `MIRROR_ADDRESS` / `MIRROR_SECURITY_ADDRESS` parameters of an install template; no dnscrypt-proxy setup is performed in this mode.

#### Host Database

- Added `database/host-database.sql`: PostgreSQL schema for dynamic, multi-tier host management (subnets, hosts, multi-NIC interfaces with DHCP support).
- Added `database/host-database-view.sql`: `v_ansible_inventory` view for inventory generation.

#### OpenRC / SysV Init

- Added `custom-security` service support for OpenRC and SysV-style init (`installer/enable-openrc-custom-security.sh`, `openrc-custom-security`, `rc-custom-security.sh`) alongside the systemd variant.

### Changed

- Installer scripts and configuration moved from the repository root to `/installer`; `scripts/mkiso.sh` copies `/installer` into the ISO.
- Installer split into `installer-step1.sh`, `installer-step2-ansible.sh` / `installer-step2-dnscrypt.sh`, `installer-step3.sh` and `installer-step4-internet.sh`; dnscrypt-proxy setup is skipped in Ansible and local mirror modes.
- `autoinstall/autoinstall.yaml` now runs the installer from `/opt/hardening` and reboots after installation.
- `README.md` abstract rewritten for the enterprise workflow, with simplified install steps and a note that the installer reboots automatically several times.

## v0.4

- Major Ubuntu update to the long-term supported 26.04 LTS version
- Bugs from previous versions fixed for a 100% clean installer workflow
- GNOME initial setup reliably removed during automated installation
- User automation / autoinstall process working 100%

### Changed

#### Ubuntu 26.04 LTS Migration

- Migrated entire project from Ubuntu 25.10 to Ubuntu 26.04 LTS.
- Updated `scripts/mkiso.sh`: ISO source/output filenames updated to `ubuntu-26.04-desktop-amd64.iso` / `ubuntu-26.04-hardened.iso`; volume label updated to `Ubuntu 26.04 LTS Hardened`.
- Updated `scripts/README.md`: host OS requirement updated to Ubuntu 26.04 LTS.
- Updated `iso/README.md`: download filename updated to `ubuntu-26.04-desktop-amd64.iso`; run directory clarified to inside the `iso/` directory.
- Updated `README.md`: all Ubuntu 25.10 version strings, section headings, ISO filenames, and download URLs updated to Ubuntu 26.04 LTS.

#### GRUB Kernel Command Line

- Removed `nomodeset` parameter from default `GRUB_KERNEL_CMDLINE` in `config.sh`; `nomodeset` forces software rendering and causes incorrect display setup on systems with Intel integrated graphics.

#### Repository Mirror Configuration

- `MIRROR_ADDRESS` configuration parameter added to `config.sh` under the `# repository mirror` group; defaults to `https://archive.ubuntu.com/ubuntu`.
- `patch-ubuntu-mirrors-https.sh` updated to replace the default `archive.ubuntu.com` URL with the configured `MIRROR_ADDRESS` value when set, enabling regional or local mirror selection without modifying the installer scripts.
- Default `MIRROR_ADDRESS` set to HTTPS to enforce encrypted package download from the default Ubuntu archive.

#### Installer / Autoinstall

- `autoinstall/autoinstall.yaml` `late-commands`: `apt-get remove gnome-initial-setup` prefixed with `curtin in-target --` to ensure the package is removed from the installed target system (without the prefix the command ran in the throwaway live installer environment only).
- Installation working directory path fixed from `/opt/hardened` to `/opt/hardening` in `autoinstall/autoinstall.yaml` `runcmd`.

#### User Script Deployment

- `config.sh` added to the per-user `~/autoinstall-scripts/` copy in `disable-services.sh` so that sourced environment variables are available in the user context.
- `prepare-user-autostart.sh`: resolved `user-autostart.tpl` using `SCRIPT_DIR="$(dirname "$0")"` instead of a bare relative path that resolved against the current working directory, fixing template copy failures when the script is invoked via `su -c`.
- `disable-services.sh`: fixed `su -c` invocation path for `disable-user-services.sh` from `./disable-user-services.sh` to `~/autoinstall-scripts/disable-user-services.sh`.

#### Snapd and GNOME User-Level Service Deactivation

- Removed incorrectly placed `systemctl --user mask` block from `disable-services.sh`; these commands ran as root without a user D-Bus session and were silently ignored.
- Per-user snap and snapd user services now masked before first login by creating `/dev/null` symlinks directly in `~/.config/systemd/user/` inside the per-user loop (equivalent to `systemctl --user mask` but session-independent).
- `gnome-initial-setup-first-login.service` added to the per-user `/dev/null` symlink list; in Ubuntu 24.04+ this user-level service is launched by GDM on first login independently of the `~/.config/gnome-initial-setup-done` marker file.

### Added

#### ISO Generation Script

- Added ISO generation script `scripts/mkiso.sh` and documentation.

#### EFI Partition Auto-Detection

- Added `scripts/get_efi_params.py`: reads EFI System Partition start and size (in 512-byte LBA sectors) directly from the ISO binary. Searches the MBR partition table first (type `0xEF`), then falls back to the GPT partition table (EFI System Partition GUID `C12A7328-F81F-11D2-BA4B-00A0C93EC93B`) to support modern Ubuntu 26.04 ISOs which use GPT.
- `scripts/mkiso.sh` updated to call `get_efi_params.py` at runtime, replacing the previously hardcoded Ubuntu 25.10 EFI offset values (`EFI_START_D`, `EFI_END_D`, `EFI_SIZE_D`, `EFI_START_S`) with values derived directly from the source ISO.

#### ISO Generation Tests

- Added `tests/test_mkiso.sh`: shell test suite for `scripts/get_efi_params.py` covering correct MBR and GPT EFI parameter extraction, arithmetic consistency of derived values (`EFI_END_D`, `EFI_START_S`), error exit on missing EFI partition, and error exit on missing ISO file.
- Added `tests/create_test_iso.py`: helper script generating minimal synthetic ISO binaries with configurable MBR or GPT partition table layouts for use as test fixtures.

#### Package Removal

- `gnome-initial-setup` added to `apt-remove-cmds.sh` to ensure the package is removed during first-boot hardening, providing a belt-and-suspenders removal in addition to the `late-commands` step in `autoinstall.yaml`.

## v0.3

- Initial ISO autogeneration support via `scripts/mkiso.sh`

### Added

#### ISO Generation Script

- Added `scripts/mkiso.sh`: automates the creation of a bootable hybrid ISO image using `xorriso`, embedding the autoinstall configuration and hardening scripts into the Ubuntu desktop ISO.
- Added `scripts/README.md`: documents dependencies (`xorriso`, `grub-pc-bin`) and the correct run procedure (from inside the `iso/` directory as root).

## v0.2

- WiFi support added with NetworkManager integration
- NTP / Chrony static server configuration introduced
- Automated multi-user installation support with per-user service management
- Firefox browser privacy and security hardening extended

### Added

#### WiFi Support

- WiFi interface configuration variables (`NET_WIFI_IF_NAME`, `NET_WIFI_AUTH_SSID`, `NET_WIFI_AUTH_PASS`) in `config.sh`
- Conditional WiFi netplan setup in `setup-netplan.sh` based on `NET_WIFI_IF_NAME`
- Special character escaping for WiFi passphrase in `setup-netplan.sh`
- `wifi-networkmanager-dns.conf`: NetworkManager DNS configuration forcing all DNS queries through dnscrypt-proxy
- `renderer: NetworkManager` set at WiFi interface level in `03-net-wifi-config.yaml`
- `wifi-networkmanager-p2p.conf`: NetworkManager configuration to disable WiFi P2P (Wi-Fi Direct) device
- `ccm` and `cmac` kernel modules added to `/etc/modules-load.d/wifi.conf` for loading at boot, required for WiFi authentication

#### NTP / Chrony Configuration

- `chrony.conf`: New NTP client configuration file with static server support, command channel bound to IPv4 localhost only, leap second processing disabled
- `NET_NTP_STATIC_SERVER` configuration parameter in `config.sh` for specifying the static NTP server IP address
- `chrony` package installed during `installer-step2.sh` via `apt-preinstall-cmds.sh`
- Chrony configuration applied conditionally only when `NET_NTP_STATIC_SERVER` is set in `config.sh`

#### GRUB / Kernel Configuration

- `GRUB_KERNEL_CMDLINE` configuration parameter in `config.sh` for customizable kernel command line parameters
- `set-grub-kernel-cmdline.sh` updated to apply kernel command line from `GRUB_KERNEL_CMDLINE` config variable

#### Automated Installation

- `autoinstall/autoinstall.yaml` updated with multi-user support (`admin` and `user1` accounts in `user-data`)
- `late-commands` added to copy hardening scripts to `/target/opt/hardening/` and remove `gnome-initial-setup`
- `runcmd` added to execute `installer-step1.sh` automatically after first boot
- `gnome-initial-setup` package removed via `late-commands` during unattended installation

#### Network Configuration

- `netplan-dns-override-part.yaml`: New YAML fragment providing `dhcp4-overrides: use-dns: no` and `nameservers: addresses: [127.0.0.1]`, appended to the ethernet netplan configuration at the end of `installer-step2.sh`

#### Documentation

- `CONFIG.md`: New documentation file describing all configuration parameters found in `config.sh` in detail, with one subsection per parameter including example values

#### User Service Management

- `prepare-user-autostart.sh`: New script handling XDG autostart configuration (split from `disable-user-services.sh`)
  - Disables autostart for geoclue, im-launch, orca, GNOME Evolution alarm, SNAP, spice-vdagent, ubuntu-advantage, ubuntu-report, update-notifier
  - Disables GNOME extensions: ding and snapd-prompting
- `user-disable-services.desktop`: New GNOME autostart desktop entry to run `disable-user-services.sh` on user login
- GNOME initial setup welcome screen disabled per user during installation
- Automatic creation of `~/.config/autostart` directory per user during installation
- Disabled GNOME donation reminder via gsettings

#### Network Hardening

- DHCPv6 explicitly disabled (`dhcp6: no`) in ethernet netplan template
- YAML `version: 2` field moved to correct position in netplan templates

#### Application Security

- Disabled WebAssembly (WASM) in Firefox (`javascript.options.wasm`, `devtools.debugger.features.wasm`)
- Disabled WebRTC media navigator in Firefox (`media.navigator.enabled`) to prevent camera/microphone enumeration and IP leakage
- Disabled captive portal service in Firefox (`network.captive-portal-service.enabled`) to prevent automatic connections to untrusted network endpoints
- Firefox `remote.prefs.recommended` disabled to prevent remote servers from overriding local configuration

### Changed

#### Service Management

- `disable-user-services.sh` refactored: XDG autostart logic moved to new `prepare-user-autostart.sh`; now focused on masking systemd user-level services
- Sleep, suspend, and hibernation masked at both system level (`disable-services.sh`) and user level (`disable-user-services.sh`)
- `systemd-hibernate-clear.service` and `systemd-hibernate-resume.service` additionally masked at both system and user level for complete hibernation prevention
- Systemd user-level snap and GNOME settings daemon services masked in `disable-user-services.sh`
- `disable-services.sh` now runs `prepare-user-autostart.sh` and `disable-user-services.sh` separately per user
- USBGuard GNOME desktop integration enabled via `gsettings` in user sessions (`usb-protection`, `usb-protection-level`)
- `user-disable-services.desktop` Exec line updated to use absolute user-specific path with `[USER_ID]` placeholder, replaced at installation time

#### Network Hardening

- DNS DHCP override (`dhcp4-overrides: use-dns: no`) and local nameserver configuration moved from `02-net-if-config.yaml` to `netplan-dns-override-part.yaml`, appended to the ethernet netplan at the end of `installer-step2.sh` to ensure dnscrypt-proxy is available before the configuration is applied
- NetworkManager DNS configuration file `/etc/NetworkManager/conf.d/90-dns.conf` permissions set to `root:root 600`
- NetworkManager P2P configuration file `/etc/NetworkManager/conf.d/91-wifi-p2p.conf` permissions set to `root:root 600`

#### Application Security

- All Firefox preferences in `firefox-global.js` locked to prevent user override: all `pref()` calls updated to use the `locked` flag
- Firefox global configuration file `firefox-global.js` permissions set to `644` in `install-non-snapd-firefox.sh`

#### Configuration

- `config.sh` supports multiple space-separated user IDs in `USER_IDS`
- `GRUB_KERNEL_CMDLINE` added to `config.sh` for customizable kernel command line parameters
- `NET_NTP_STATIC_SERVER` added to `config.sh` for static NTP server IP address
- Improved variable quoting throughout `config.sh`

#### Installer

- `installer-step1.sh`: `systemctl daemon-reload` added at end to apply systemd configuration changes
- `installer-step2.sh`: appends `netplan-dns-override-part.yaml` to ethernet netplan configuration to ensure DNS DHCP override is applied after dnscrypt-proxy installation

## v0.1

- Initial release of the Hardened Ubuntu project
- Core system hardening: DNS-over-HTTPS, IOMMU, USBGuard, sysctl, and service disabling
- SNAP and snapd completely removed; Firefox installed as a native non-SNAP package
- Fully automated installation via Ubuntu autoinstall with custom ISO generation

### Added

#### Core Security Features

- All DNS traffic routed through `dnscrypt-proxy` using DNS-over-HTTPS (DoH), encrypting DNS queries end-to-end to prevent interception and spoofing
- `NextDNS` integrated with configurable SDNS stamps, providing encrypted DNS filtering with customizable security policies
- Strict IOMMU hardening configured to prevent DMA-based attacks from malicious or compromised hardware devices
- `USBGuard` deployed to enforce USB device access control policies, blocking unauthorized USB devices from accessing the system
- Multicast capabilities disabled system-wide including mDNS resolution, eliminating local network service discovery attack surface
- Kernel debugging features disabled to prevent information disclosure through kernel debug interfaces
- Core dumps disabled system-wide to prevent sensitive process memory content from being written to disk
- Unnecessary kernel modules blacklisted (Intel ME, Thunderbolt, etc.) to prevent unauthorized hardware access and reduce attack surface
- `IPv6` protocol disabled across the entire system, reducing the network attack surface to IPv4 only

#### Network Configuration

- `netplan`-based network management deployed as a replacement for `NetworkManager`, providing declarative static network configuration
- Network interfaces bound to MAC addresses with static IP configuration, ensuring consistent interface assignment and preventing unauthorized reconfiguration
- Configurable MTU settings applied per network interface, allowing optimization for specific network environments
- `systemd-resolved` integrated with `dnscrypt-proxy` to route all DNS queries through encrypted DNS-over-HTTPS, ensuring no plaintext DNS leakage
- All Ubuntu APT mirror URLs enforced to use HTTPS, preventing package download interception and tampering attacks
- Static `NextDNS` host entries configured to enable bootstrap DNS resolution before `dnscrypt-proxy` becomes fully operational

#### System Hardening

- Comprehensive `sysctl` parameter hardening applied covering kernel domain name configuration, network security parameters, kernel hardening options, and core dump prevention
- Global system limits configured via `/etc/security/limits.conf` to restrict per-user resource usage and prevent local denial-of-service attacks
- `GRUB` kernel command line hardened with security-focused boot parameters including IOMMU enforcement and kernel lockdown options
- Custom `systemd` security service deployed to enforce multicast restrictions and kernel module blacklisting at runtime after each system boot

#### Package Management

- `SNAP` package management system and `snapd` daemon completely removed from the system, eliminating the sandboxed application runtime and its associated network communication
- `firefox-esr` installed directly from the Mozilla APT repository as a non-SNAP native package, replacing the default SNAP-based Firefox installation
- Telemetry services `ubuntu-report` and `ubuntu-insights` automatically removed during installation to prevent user data collection and transmission
- Unnecessary packages removed including `avahi`, `bluez`, and `NetworkManager` to reduce the system attack surface and eliminate unused network-facing services
- Automated unattended upgrades disabled to prevent unexpected system modifications during operation that could interfere with the hardened configuration
- Automated UEFI firmware updates disabled to prevent uncontrolled firmware changes that could undermine system integrity

#### Service Management

- Comprehensive `systemd` service disabling implemented covering Ubuntu FAN networking (VXLAN, UDP tunneling), telemetry and reporting services, Bluetooth services, `avahi`/mDNS services, and `apport` crash reporting
- `dbus` service configuration hardened to restrict inter-process communication capabilities and reduce the exposed system bus attack surface
- User-level service management configured via XDG autostart to disable unnecessary services automatically on each user session start

#### Application Security

- Global hardened `Firefox` configuration deployed via `policies.json`, applying privacy and security settings system-wide for all users without requiring per-user configuration
- Device access permissions disabled in `Firefox` including camera, microphone, and geolocation access, protecting user privacy against unauthorized sensor access
- Media autoplay disabled in `Firefox` to prevent automatic execution of potentially malicious or unwanted media content on page load
- Network proxy settings disabled in `Firefox` to enforce direct connections, preventing proxy-based traffic interception
- Captive portal detection disabled in `Firefox` to prevent automatic connections to untrusted network endpoints on captive network join

#### Installation Scripts

- `installer-step1.sh`: Initial system hardening script designed to run without network access, performing APT mirror URL patching to HTTPS, static `NextDNS` host configuration, `netplan` network setup, unnecessary package removal, `systemd` service disabling, kernel module blacklisting, system resource limits and `sysctl` parameter configuration, and `GRUB` kernel command line hardening
- `installer-step2.sh`: Security components installation script requiring network access, performing system package updates, `USBGuard` installation and configuration, `dnscrypt-proxy` installation and DNS-over-HTTPS setup, and `libnss-resolve` installation for CLI DNS resolution through the encrypted resolver
- `installer-step3.sh`: Package installation and user configuration script installing essential packages (`aptitude`, `intel-microcode`, `vim`, `kate`, `xterm`, `foot`), development tools (`docker.io`, `build-essential`, `debhelper`, `pbuilder`, `devscripts`), applications (GIMP, OpenSC, VLC), configuring `firefox-esr` with hardened policies, completing `SNAP` removal, and enabling custom `systemd` security services

#### Automated Installation

- Ubuntu autoinstall configuration template provided to automate the initial Ubuntu installation process without manual intervention
- Automated USB installation support implemented to enable fully unattended system deployment from bootable USB media
- Custom ISO generation scripts created using `xorriso` to build bootable installation media with the autoinstall configuration embedded
- Late-command automation support added to execute hardening scripts automatically at the end of the Ubuntu installation process
- Post-installation hardening workflows configured to apply all security settings automatically after the base system installation completes

#### Configuration Management

- Centralized configuration file (`config.sh`) introduced to consolidate all installation parameters in a single location, simplifying per-site customization
- Network interface parameters managed centrally in `config.sh` including MAC address binding, static IP address, gateway, and MTU settings
- `NextDNS` configuration managed via `config.sh` including SDNS stamp URLs and static resolver host entries required for bootstrap DNS
- Kernel domain name settings configurable via `config.sh` to adapt the installation to specific organizational network environments
- User ID management configured in `config.sh` supporting multiple space-separated user IDs for consistent multi-user installation
- Template-based configuration processing implemented for `dnscrypt-proxy` configuration, `netplan` YAML network templates, `sysctl` parameter configuration, and XDG autostart desktop entry templates

#### Documentation

- Comprehensive `README.md` created covering the project abstract and security rationale, Ubuntu 25.10 key features overview, security concerns present in default Ubuntu, Hardened Ubuntu security features, preserved components documentation, prerequisites and system requirements, `NextDNS` configuration guide, step-by-step installation instructions, DNS verification procedures, automated USB installation guide, Table of Contents for easy navigation, code examples with proper syntax highlighting, Markdown alerts (warnings, tips, notes), and proper academic style and grammar throughout
- Autoinstall `README` created with `netplan` configuration examples to guide network setup during automated installation
- Debconf selections documented for automated package configuration, enabling fully unattended installation without interactive prompts

### Security

- All DNS traffic encrypted using DNS-over-HTTPS via `dnscrypt-proxy`, protecting against DNS spoofing and interception
- `USBGuard` deployed to enforce USB device access policies, mitigating USB-based hardware attacks
- Kernel parameters hardened via `sysctl` configuration: `ptrace` scope restricted, `kexec` disabled, address space randomization enforced
- Bluetooth, IPv6 stack, and multicast capabilities disabled system-wide, eliminating related attack vectors
- Core dump generation and kernel debugging interfaces disabled, preventing sensitive memory content disclosure
- Firefox browser hardened globally via `policies.json` with privacy-focused configuration defaults
- Telemetry and tracking services eliminated from the system, preventing user data collection

### Changed

- `NetworkManager` replaced with `netplan`-based static network configuration bound to MAC address
- Firefox transitioned from SNAP-based installation to native `firefox-esr` from the Mozilla APT repository
- All Ubuntu APT repository URLs enforced to use HTTPS, preventing package integrity attacks

### Removed

- `SNAP` package management system and `snapd` daemon removed from the system
- Telemetry services `ubuntu-report` and `ubuntu-insights` removed to prevent user data collection
- Automated unattended upgrades disabled to prevent unexpected system modifications
- Automated UEFI firmware updates disabled to prevent uncontrolled firmware changes
- `avahi` daemon and mDNS services removed, disabling local network service discovery
- Bluetooth support packages removed to eliminate wireless peripheral attack surface
- `NetworkManager` removed in favor of `netplan`-managed static network configuration
- IPv6 protocol support disabled across all network interfaces to reduce attack surface
- Multicast DNS resolution disabled to prevent local network information exposure
- Core dump generation disabled to prevent sensitive process memory disclosure
- Kernel debugging features disabled to prevent kernel space information leakage
- Unnecessary kernel modules (Intel ME, Thunderbolt, etc.) blacklisted to prevent unauthorized device access
- `update-notifier` package removed to eliminate automated update notification prompts
