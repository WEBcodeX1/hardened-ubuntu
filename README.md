# Abstract

Version `0.5` now includes full Ansible support. The base hardening system has also
been updated with a lightweight template engine that makes it easy to generate and
manage configuration templates for building host-specific auto-install ISOs. Manual 
reboots are no longer required—the installer now runs fully automated.

Together, these updates enable enterprise-level provisioning, making parallel multi-host
installations effortless—especially when paired with a local mirror. While full automated
PXE and DHCP/DNS setup is not yet built in, you can use generative AI to easily extend
the provided Ansible base roles.

Hardened Ubuntu `0.5` has been updated to use Ubuntu `26.04.1`. With Ubuntu `26.04.2`
scheduled to bring Hardware Enablement (HWE) stack improvements—including updated Wayland
components—this release lays a solid foundation for what's next.

## Provisioning Workflow

![HardenedUbuntuProvisioningWorkflow](/diagram/Hardened-Ubuntu-Provisioning-Workflow.png)

## Simple Provisioning Steps

The following steps reflect a typical host installation:

1. Configure local DHCP/DNS and a static MAC-to-IP reservation for each workstation.
2. Create a host-specific template under `/config/<template-id>`.
3. Enable the template by running `cd /config && ./enable-config.sh <template-id>`, then build the bootable ISO.
4. Boot the target machine via PXE or USB, or attach the ISO to a VM.
5. Start the Hardened Ubuntu installer and let it reboot automatically through the prepared stages.
6. Run the Ansible playbook (`site.yml` or `site_offline.yml`). The `hardened_ubuntu_wait_baseinstall` role waits for SSH and `/opt/hardening/installer-step4.done`, then applies the remaining roles.

## Background & Security Rationale

Transmitting DNS traffic unencrypted over the internet represents a significant security vulnerability.
Additionally, modern operating systems and internet browsers have become increasingly bloated with
unnecessary and potentially insecure components.

Historically, building Linux systems from source (such as Hardened Linux From Scratch) provided
robust security. However, such approaches prove impractical for real-world enterprise or carrier-grade
deployments due to the substantial effort required for stable, continuous updates and maintenance.

Experience has demonstrated that while established Linux distributions like Ubuntu offer numerous
advantages, they also present significant security concerns and default configurations unsuitable for
production environments without proper hardening.

This repository addresses these shortcomings by providing a comprehensive hardening solution for
Ubuntu 26.04 LTS workstation systems, enabling production-ready deployment within minutes.

**Additional Resources:**

- For detailed information about Hardened Ubuntu and NextDNS security configuration, see: [Hardened Ubuntu NextDNS Security Guide](https://www.der-it-pruefer.de/security/Hardened-Ubuntu-NextDNS-Security)
- Download autointall-ready ISO at [https://download.webcodex.de/iso/ubuntu-26.04-hardened.iso](https://download.webcodex.de/iso/ubuntu-26.04-hardened.iso)

## Table of Contents

- [Abstract](#abstract)
  - [Provisioning Workflow](#provisioning-workflow)
  - [Simple Provisioning Steps](#simple-provisioning-steps)
  - [Background & Security Rationale](#background--security-rationale)
  - [1.1. Ubuntu 26.04 LTS Key Features](#11-ubuntu-2604-lts-key-features)
  - [1.2. Security Concerns in Default Ubuntu 26.04 LTS](#12-security-concerns-in-default-ubuntu-2604-lts)
- [2. Hardened Ubuntu 26.04 LTS (Desktop)](#2-hardened-ubuntu-2604-lts-desktop)
  - [2.1. Security Features](#21-security-features)
  - [2.2. Preserved Components](#22-preserved-components)
  - [2.3. Prerequisites](#23-prerequisites)
- [3. Secure DNS with NextDNS](#3-secure-dns-with-nextdns)
  - [3.1. Requirements](#31-requirements)
  - [3.2. Infrastructure](#32-infrastructure)
- [4. Build Installer ISO](#4-build-installer-iso)
  - [4.1. Overview](#41-overview)
  - [4.2. Templates](#42-templates)
  - [4.3. System Parameters](#43-system-parameters)
  - [4.4. Building the ISO](#44-building-the-iso)
- [5. Autoinstallation Internals](#5-autoinstallation-internals)
  - [5.1. Default Configuration](#51-default-configuration)
  - [5.2. Custom ISO Build](#52-custom-iso-build)

## 1.1. Ubuntu 26.04 LTS Key Features

- XServer-less, 100% Wayland architecture (GNOME 49)
- Enhanced service dependency management and customization (systemd)
- Significantly improved YAML-based auto-installation
- Hardware-based hard drive encryption using TPM 2.0+ (experimental)

## 1.2. Security Concerns in Default Ubuntu 26.04 LTS

Ubuntu 26.04 LTS ships with several security-relevant features enabled by default that provide insufficient administrative control:

- Fully automated unattended upgrades
- Automated UEFI firmware updates
- Ubuntu FAN networking (VXLAN, UDP tunneling)
- Telemetry services (ubuntu-report, ubuntu-insights)
- SNAP package management system
- NetworkManager-controlled networking (non-netplan)
- HTTP-based mirror URLs (non-HTTPS)

> [!WARNING]
> Automated update processes combined with DNS poisoning attacks present severe security risks.

# 2. Hardened Ubuntu 26.04 LTS (Desktop)

This repository provides comprehensive hardening configurations for default Ubuntu 26.04 LTS Desktop installations, specifically designed for software development and workstation environments.

The solution aims to achieve an optimal balance between usability and security.

## 2.1. Security Features

- Complete DNS traffic encryption using DNS-over-HTTPS (DoH), including shell traffic
- Strict IOMMU hardening
- Netplan-based network management
- USB attack protection via USBGuard
- Disable multicast capabilities (including DNS resolution)
- Disable kernel debugging
- Disable core dumps
- Blacklist unnecessary kernel modules (e.g., Intel ME)
- Disable runtime kernel module loading
- Firefox ESR from native repository (non-Snap)
- Complete Snap and `snapd` removal
- Global hardened Firefox configuration
- Disable automated unattended upgrades
- Harden global `sysctl` parameters
- Disable Thunderbolt
- Disable Internet Protocol version 6 (IPv6)

## 2.2. Preserved Components

- systemd
- CUPS (printing system)

> [!TIP]
> For systemd-free Linux distributions, consider Devuan (https://www.devuan.org/).

## 2.3. Prerequisites

- Ubuntu 26.04.1 LTS Desktop ISO image
- An existing Ubuntu Workstation or Server for the ISO generation process
- PXE server or USB boot media creator (such as `dd` or Rufus)
- Local DHCP, DNS, and NTP services (preferably `dnsmasq` with DHCP option 42 configured)

```bash
# install xorriso and grub-pc-bin
sudo apt-get install xorriso grub-pc-bin
```

# 3. Secure DNS with NextDNS

NextDNS represents a modern DNS security solution designed with privacy and security as primary considerations. It provides comprehensive DNS security with advanced filtering capabilities, including:

- Tracking site blocking
- Advertisement filtering
- Community-maintained security templates

Hardened Ubuntu configures a single DNS-over-HTTPS (DoH) NextDNS endpoint for all DNS queries and enforces strict settings so that no unencrypted DNS fallback occurs.

## 3.1. Requirements

- Active NextDNS account
- Secure SDNS stamp (available from NextDNS account dashboard)

## 3.2. Infrastructure

To establish secure DNS infrastructure and prevent DNS-based attacks:

- Route all DNS traffic to NextDNS DoH servers
- Block unencrypted DNS queries to internal and external routers
- Verify DoH requests are directed to correct IP addresses

# 4. Build Installer ISO

This section provides step-by-step instructions for building and booting a single customized
autoinstall ISO. Since version `0.5`, the following behavior has changed:

- The base installation now runs completely unattended, handling all required reboots automatically.
- Base installation scripts have been moved to `/installer`.
- Most parts of the hardening installation process can now also be triggered by integrated Ansible roles.
- Because Ansible cannot bootstrap a bare-metal system on its own, the Hardened Ubuntu auto-installer handles the initial OS deployment and prepares the host for Ansible provisioning.

## 4.1. Overview

With version `0.5`, the project's primary goals have shifted toward reliable, fast, parallel
workstation installations—a standard practice in enterprise and carrier environments.

Each logical group of installation steps has been ported into an Ansible role, some of which
require internet access (e.g., Firefox-ESR and NextDNS). Review your network configuration carefully
before running the playbooks, as misconfiguration can cause a network lockout. For example, the
NextDNS role blocks all unencrypted outgoing DNS traffic; if your host is not multi-homed (with
an internal DNS fallback) or uses invalid NextDNS credentials, it will lose DNS resolution and
appear disconnected from the network.

## 4.2. Templates

A config template is a host-specific directory at `/config/<template_id>` containing
`config.sh` (exported installer settings), `apt-install-user.sh` (additional packages),
and `ssh-keys/` (public keys for users listed in `DEPLOY_SSH_KEYS`). The included
`workstation1` and `workstation2` directories are examples.

From the repository root, copy an example and edit its settings, package script, and
public keys for the target host. Replace the empty example keys with the actual public
keys named `sshkey-<user>.pub`; do not put private keys in the template. See
[section 4.3](#43-system-parameters) and [config/README.md](config/README.md) for settings.

```bash
cp -a config/workstation1 config/my-workstation
# Edit config/my-workstation/config.sh, apt-install-user.sh, and ssh-keys/
mkdir -p installer/ssh-keys
cd config
./enable-config.sh my-workstation
cd ..
```

Activation copies the selected files into `installer/` and generates the autoinstall
GRUB entry. Re-activate after changing the template. Continue with
[section 4.4](#44-building-the-iso) to generate the ISO.

## 4.3. System Parameters

Set and export the applicable parameters in the selected template's `config.sh`.
The following is an illustrative inventory; adjust values for the target host and
installation mode. Optional WiFi and NextDNS settings are only needed when those
features are used. See [config/README.md](config/README.md) for further details.

```bash
# Installation mode: Ansible takes precedence over local mirror mode
export ANSIBLE_INSTALL="true"
# Alternatively, unset ANSIBLE_INSTALL and enable this for local mirror mode:
# export LOCAL_INSTALL="true"
# Leave both unset for direct internet installation.

# Public keys to deploy (space-separated usernames)
export DEPLOY_SSH_KEYS="root"

# Optional installer boot parameters (distinct from the installed system's GRUB options)
export INSTALLER_GRUB_CMDLINE=""
export INSTALLER_BE_QUIET="true"             # Set to "false" to omit quiet splash

# Repository mirror
export MIRROR_ADDRESS="http://archive.your-mirror.localnet/ubuntu"
export MIRROR_SECURITY_ADDRESS="http://security.your-mirror.localnet/ubuntu"

# Network interface configuration
export NET_IF_NAME="enp2s0"                  # NIC name
export NET_IF_MACADDRESS="12:34:56:78:9a:9b" # Interface MAC
export NET_IF_MTU="9000"                     # MTU size

# Netplan wifi (leave empty to skip WiFi configuration)
export NET_WIFI_IF_NAME="wlp0s20f3"          # WiFi interface name
export NET_WIFI_AUTH_SSID="Wifi-SSID"        # WiFi SSID
export NET_WIFI_AUTH_PASS="Wifi-Password"    # WiFi passphrase

# Chronyd NTP static server (installer period)
export NET_NTP_STATIC_SERVER="192.168.1.1"   # Static NTP server IP

# Grub kernel command line options (optional)
export GRUB_KERNEL_CMDLINE="ipv6.disable=1 iommu.strict=1"

# NextDNS configuration
export NEXTDNS_ID="a1b2c3"                   # NextDNS configuration ID
export NEXTDNS_STAMP="Base64Hash"            # SDNS stamp

# Kernel configuration
export HOST_NAME="host1"                     # Template metadata; Ansible uses inventory_hostname
export KERNEL_DOMAIN_NAME="domain.name"      # Kernel domain name

# System users (must exist in autoinstall.yaml, space-separated)
export USER_IDS="administrator user1"
```

## 4.4. Building the ISO

Download `ubuntu-26.04.1-desktop-amd64.iso` into the repository's `iso/` directory.
After activating the template and installing the prerequisites in
[section 2.3](#23-prerequisites), run from the repository root:

```bash
cd iso
sudo ../scripts/mkiso.sh
```

The script must run as root from `iso/`. It creates
`iso/ubuntu-26.04.1-hardened.iso`, ready to write to USB or attach to a VM.

# 5. Autoinstallation Internals

## 5.1. Default Configuration

The ISO uses `autoinstall/autoinstall.yaml` as shown below. It creates the
`administrator` identity (`Sysadmin User`) and `user1` (`User Name`). The latter
uses `/bin/sh`, belongs to the `users` group, and has an unlocked password. Both
use the same default password, `password`; replace the hashes with unique secure
password hashes before deployment. The configuration uses a direct disk layout,
disables kernel crash dumps, and reboots after installation.

```yaml
autoinstall:
  version: 1
  timezone: "Europe/Berlin"
  locale: "en_US.UTF-8"
  keyboard:
    layout: de
    variant: ""
    toggle: null
  identity:
    realname: 'Sysadmin User'
    username: administrator
    password: '$y$j9T$u2.Sxog5EGXbH1sqVnrVD.$Qi76Enig/FpDS92jEhxsa6fLSZh4KwOMSEqfr8TH8L.'
    hostname: ubuntu-autoinstall
  storage:
    layout:
      name: direct
  kernel-crash-dumps:
    enabled: false
  user-data:
    users:
      - name: user1
        gecos: 'User Name'
        passwd: '$y$j9T$u2.Sxog5EGXbH1sqVnrVD.$Qi76Enig/FpDS92jEhxsa6fLSZh4KwOMSEqfr8TH8L.'
        shell: /bin/sh
        groups: users
        lock_passwd: false
    runcmd:
      - cd /opt/hardening && chmod u+x *.sh && ./installer-step1.sh
      - touch /opt/hardening/installer-step1.started
  late-commands:
    - mkdir -p /target/opt/hardening
    - cp -r /cdrom/hardening/* /target/opt/hardening/
    - curtin in-target -- apt-get remove -qy gnome-initial-setup
  shutdown: reboot
```

## 5.2. Custom ISO Build

1. **Download Ubuntu 26.04.1 LTS Desktop ISO** from the official Ubuntu website.
2. **Create the autoinstall ISO** by adding your customized autoinstall.yaml. The
   current `scripts/mkiso.sh` is shown below; run it from `iso/` as in
   [section 4.4](#44-building-the-iso), rather than pasting it into a shell:

```bash
#!/bin/sh

UBUNTU_VERSION="26.04.1"
ISO_FILE="ubuntu-${UBUNTU_VERSION}-desktop-amd64.iso"

# copy eltorito image for hybrid iso (non-efi part)
mkdir -p /boot/grub/i386-pc
cp -Ra /usr/lib/grub/i386-pc/eltorito.img /boot/grub/i386-pc/eltorito.img

# extract Ubuntu ISO
mkdir -p /tmp/ubuntu-iso /tmp/ubuntu-custom
mount -o loop "${ISO_FILE}" /tmp/ubuntu-iso
cp -rT /tmp/ubuntu-iso /tmp/ubuntu-custom

# add autoinstall configuration
mkdir -p /tmp/ubuntu-custom/autoinstall
cp ../autoinstall/autoinstall.yaml /tmp/ubuntu-custom/

# copy hardening scripts to ISO
mkdir -p /tmp/ubuntu-custom/hardening
cp -Ra ../installer/* /tmp/ubuntu-custom/hardening/

# add grub autoinstall entry
sed -i "7r ../autoinstall/grub-autoinstall-entry.cfg" /tmp/ubuntu-custom/boot/grub/grub.cfg

# Read EFI partition offsets directly from the ISO's MBR partition table.
# EFI_START_D / EFI_END_D  -> xorriso --interval:local_fs 'd' (512-byte disk sector) suffix
# EFI_SIZE_D               -> xorriso -boot-load-size and size_Xd (512-byte disk sectors)
# EFI_START_S              -> xorriso appended_partition_2_start 's' (2048-byte ISO sector) suffix
EFI_PARAMS=$(python3 "$(dirname "$0")/get_efi_params.py" "${ISO_FILE}")
EFI_START_D=$(echo "${EFI_PARAMS}" | cut -d' ' -f1)
EFI_SIZE_D=$(echo "${EFI_PARAMS}" | cut -d' ' -f2)
EFI_END_D=$(( EFI_START_D + EFI_SIZE_D - 1 ))
EFI_START_S=$(( EFI_START_D / 4 ))

# create custom (hybrid) ISO
xorriso \
  -as mkisofs \
  -V "Ubuntu 26.04 LTS Hardened" \
  --modification-date="$(date -u +"%Y%m%d%H%M%S00")" \
  --grub2-mbr --interval:local_fs:0s-15s:zero_mbrpt,zero_gpt:"${ISO_FILE}" \
  --protective-msdos-label \
  -partition_cyl_align off \
  -partition_offset 16 \
  --mbr-force-bootable \
  -append_partition 2 28732ac11ff8d211ba4b00a0c93ec93b --interval:local_fs:"${EFI_START_D}d-${EFI_END_D}d"::"${ISO_FILE}" \
  -appended_part_as_gpt \
  -iso_mbr_part_type a2a0d0ebe5b9334487c068b6b72699c7 \
  -c '/boot.catalog' \
  -b '/boot/grub/i386-pc/eltorito.img' \
  -no-emul-boot \
  -boot-load-size 4 \
  -boot-info-table \
  --grub2-boot-info \
  -eltorito-alt-boot \
  -e "--interval:appended_partition_2_start_${EFI_START_S}s_size_${EFI_SIZE_D}d:all::" \
  -no-emul-boot \
  -boot-load-size "${EFI_SIZE_D}" \
  -o ubuntu-${UBUNTU_VERSION}-hardened.iso \
  /tmp/ubuntu-custom/
```

3. **Write the ISO to USB** using tools like Rufus (Windows) or dd (Linux):

**Using Rufus (Windows):**
- Download Rufus from https://rufus.ie/
- Select your USB drive
- Select the custom ISO file
- **Important:** Set Partition scheme to "GPT" for UEFI/Secure Boot
- Click "Start"

**Using dd (Linux):**
```bash
# from the repository root
# find your usb device
lsblk

# write the iso to usb (replace sdx with your usb device)
sudo dd if=iso/ubuntu-26.04.1-hardened.iso of=/dev/sdX bs=4M status=progress oflag=sync
```
