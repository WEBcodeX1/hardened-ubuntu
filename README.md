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

- [1. Abstract](#1-abstract)
  - [1.1. Ubuntu 26.04 LTS Key Features](#11-ubuntu-2604-lts-key-features)
  - [1.2. Security Concerns in Default Ubuntu 26.04 LTS](#12-security-concerns-in-default-ubuntu-2604-lts)
- [2. Hardened Ubuntu 26.04 LTS (Desktop)](#2-hardened-ubuntu-2604-lts-desktop)
  - [2.1. Security Features](#21-security-features)
  - [2.2. Preserved Components](#22-preserved-components)
  - [2.3. Prerequisites](#23-prerequisites)
- [3. Secure DNS Configuration with NextDNS](#3-secure-dns-configuration-with-nextdns)
  - [3.1. Requirements](#31-requirements)
  - [3.2. Infrastructure Configuration](#32-infrastructure-configuration)
- [4. Installation Instructions](#4-installation-instructions)
  - [4.1. Overview](#41-overview)
  - [4.2. Configure System Parameters](#42-configure-system-parameters)
  - [4.3. Initial System Hardening (No Network Required)](#43-initial-system-hardening-no-network-required)
  - [4.4. Install Security Components (Network Required)](#44-install-security-components-network-required)
  - [4.5. Verify DNS-over-HTTPS Configuration](#45-verify-dns-over-https-configuration)
  - [4.6. Install Packages and User Configuration](#46-install-packages-and-user-configuration)
  - [4.7. Installation Complete](#47-installation-complete)
- [5. Automated USB Installation](#5-automated-usb-installation)
  - [5.1. Autoinstall Configuration](#51-autoinstall-configuration)
    - [5.1.1. Configuration File Structure](#511-configuration-file-structure)
    - [5.1.2. Customizing Autoinstall Configuration](#512-customizing-autoinstall-configuration)
  - [5.2. Creating Bootable USB Installation Medium](#52-creating-bootable-usb-installation-medium)
  - [5.3. Post-Installation Hardening](#53-post-installation-hardening)
  - [5.4. Fully Automated Installation with Late Commands](#54-fully-automated-installation-with-late-commands)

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
- Disabled multicast capabilities (including DNS resolution)
- Disabled kernel debugging
- Disabled core dumps
- Blacklisted unnecessary kernel modules (e.g., Intel ME)
- Firefox ESR from native repository (non-SNAP)
- Complete SNAP and snapd removal
- Global hardened Firefox configuration
- Disabled automated unattended upgrades
- Hardened global sysctl parameters
- Disabled Thunderbolt
- Disabled Internet Protocol version 6 (IPv6)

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

# 3. Secure DNS Configuration with NextDNS

NextDNS represents a modern DNS security solution designed with privacy and security as primary considerations. It provides comprehensive DNS security with advanced filtering capabilities, including:

- Tracking site blocking
- Advertisement filtering
- Community-maintained security templates

Hardened Ubuntu configures a single DNS-over-HTTPS (DoH) NextDNS endpoint for all DNS queries and enforces strict settings so that no unencrypted DNS fallback occurs.

## 3.1. Requirements

- Active NextDNS account
- Secure SDNS stamp (available from NextDNS account dashboard)

## 3.2. Infrastructure Configuration

To establish secure DNS infrastructure and prevent DNS-based attacks:

- Route all DNS traffic to NextDNS DoH servers
- Block unencrypted DNS queries to internal and external routers
- Verify DoH requests are directed to correct IP addresses

# 4. Installation Instructions

This section provides step-by-step instructions for installing and configuring the hardened Ubuntu 26.04 LTS system.
Since version `0.5` the following behavior has changed:

- Base installation does **not** require manual interception / reboots anylonger.
- Base installation scripts moved to `/installer`.
- Most parts of the hardening installation process can also be triggered by integrated Ansible role.
- Ansible is not bootstrap-capable, Hardened Ubuntu auto-installer 

## 4.1. Overview

The installation process consists of three main scripts that must be executed in sequence:

1. **installer-step1.sh** - Initial system hardening (no network required)
2. **System reboot** - Required to apply kernel and boot configurations
3. **installer-step2.sh** - Network-dependent security components (requires network)
4. **DNS verification** - Validate DNS-over-HTTPS functionality
5. **installer-step3.sh** - Final package installation and user configuration

> [!WARNING]
> **A system reboot is required after each installer step** (including after step 1).
> Do not proceed to the next step without rebooting first.

## 4.2. Configure System Parameters

**IMPORTANT:** Before running any installer scripts, you must configure your system-specific parameters in `/hardening/config.sh` on the installation media. For a full description of all available parameters, see [CONFIG.md](CONFIG.md).

Edit the configuration file with your environment settings:

```bash
# edit config.sh with your system configuration
vim config.sh
```

Configure the following parameters:

```bash
# Repository mirror
export MIRROR_ADDRESS="https://archive.ubuntu.com/ubuntu"

# Network interface configuration
export NET_IF_NAME="enp2s0"                  # NIC name
export NET_IF_MACADDRESS="12:34:56:78:9a:9b" # interface MAC
export NET_IF_MTU="9000"                     # MTU size

# Netplan wifi (leave empty to skip WiFi configuration)
export NET_WIFI_IF_NAME="wlp0s20f3"          # WiFi interface name
export NET_WIFI_AUTH_SSID="Wifi-SSID"        # WiFi SSID
export NET_WIFI_AUTH_PASS="Wifi-Password"    # WiFi passphrase

# Chronyd NTP server (optional)
export NET_NTP_STATIC_SERVER="192.168.1.1"   # static NTP server IP

# Grub kernel command line options (optional)
export GRUB_KERNEL_CMDLINE="i915.enable_dc=0 i915.enable_psr=0 intel_idle.max_cstate=1"

# NextDNS configuration
export NEXTDNS_ID="a1b2c3"                   # NextDNS configuration ID
export NEXTDNS_STAMP="Base64Hash"            # SDNS stamp

# Kernel configuration
export KERNEL_DOMAIN_NAME="domain.name"      # kernel domain name

# System users (must exist in autoinstall.yaml, space-separated)
export USER_IDS="administrator user1"
```

**To find your network interface name:**
```bash
ip link show
```

**To find your network interface MAC address:**
```bash
ip link show <interface_name>
```

## 4.3. Initial System Hardening (No Network Required)

The first installer script performs the initial hardening configuration. This script **must be executed without network access** to prevent potential security issues during configuration.

**What it does:**
- Patches Ubuntu mirror URLs to use HTTPS
- Configures static NextDNS addresses in `/etc/hosts`
- Sets up netplan network configuration
- Removes unwanted packages (avahi, bluez, telemetry services, etc.)
- Disables insecure system and D-Bus services
- Blacklists unnecessary kernel modules
- Configures system limits and sysctl parameters
- Sets kernel command line parameters in GRUB

**Execute the script:**

```bash
# clone or download the repository
git clone https://github.com/WEBcodeX1/hardened-ubuntu.git
cd hardened-ubuntu

# make sure config.sh is properly configured (see chapter 4.2.)
# run the first installer script as root
sudo ./installer-step1.sh
```

**After completion, reboot the system:**

```bash
sudo reboot
```

> [!WARNING]
> **After the step 1 reboot, wait approximately 2 minutes before logging in.**
> The system requires time to complete asynchronous initialization tasks.
>
> - **Log in as the sysadmin user first** before any other user account.
> - **Each configured user (`USER_IDS`) must log in at least once** before proceeding to the
>   next installer step, so that per-user service settings and autostart configurations are
>   applied correctly on first login.

## 4.4. Install Security Components (Network Required)

After rebooting, the second installer script must be executed. This script **requires network access** and will install base security requirements.

**What it does:**
- Updates and upgrades system packages
- Installs USBGuard for USB attack protection
- Installs dnscrypt-proxy for DNS-over-HTTPS
- Installs libnss-resolve for command-line DNS resolution
- Configures systemd-resolved to use local dnscrypt-proxy
- Configures dnscrypt-proxy with your NextDNS settings
- Disables and masks the dnscrypt-proxy-resolvconf service

**Execute the script:**

```bash
cd /opt/hardening/
sudo ./installer-step2.sh
```

> [!WARNING]
> **A system reboot is required after completing step 2** before proceeding to step 3.

After installer-step2.sh completes, you **must verify** that DNS encryption is working correctly.

**Check dnscrypt-proxy service status:**

```bash
systemctl status dnscrypt-proxy
```

The service should be **active (running)** and show no errors.

**Verify DNS resolution is working:**

```bash
# test dns resolution
nslookup github.com

# check that dns queries are going through dnscrypt-proxy
sudo journalctl -u dnscrypt-proxy -n 50
```

If the service is not running or shows errors, troubleshoot before proceeding to the next step.

## 4.6. Install Packages and User Configuration

The final installer script installs additional packages and applies user-based security settings.

**What it does:**
- Updates and upgrades all system packages
- Installs essential packages (aptitude, intel-microcode, vim, kate, xterm, foot)
- Installs development tools (docker.io, build-essential, debhelper, pbuilder, devscripts)
- Installs applications (GIMP, OpenSC, VLC)
- Installs Firefox ESR from Mozilla repository (non-SNAP version)
- Applies global hardened Firefox configuration
- Removes SNAP desktop applications and icons
- Enables custom OpenRC/SysV security service
- Disables ubuntu-fan network service

**Execute the script:**

```bash
cd hardened-ubuntu
sudo ./installer-step3.sh
```

> [!WARNING]
> **A system reboot is required after completing step 3** to apply all user-level service and
> autostart configuration changes.

After completing all steps, your Ubuntu 26.04 LTS system is hardened and ready for use. The system includes:

- Encrypted DNS traffic via DNS-over-HTTPS
- Enhanced security configurations
- Hardened kernel parameters
- Removed telemetry and unnecessary services
- USB attack protection
- Firefox ESR with security-focused configuration

# 5. Automated USB Installation

For automated deployments, you can integrate the hardening scripts into a USB installation medium using Ubuntu's autoinstall feature.

## 5.1. Autoinstall Configuration

The repository includes a template autoinstall configuration at `/autoinstall/autoinstall.yaml`. This file can be customized and integrated into an Ubuntu 26.04 LTS installation ISO.

### 5.1.1. Configuration File Structure

> [!NOTE]
> The following excerpt is a simplified example and does **not** contain installation commands. The full configuration used in the installation process can be found in [`/autoinstall/autoinstall.yaml`](autoinstall/autoinstall.yaml). For detailed documentation, see [`/autoinstall/README.md`](autoinstall/README.md).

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
    realname: 'User Name'
    username: userid
    password: '$y$j9T$u2.Sxog5EGXbH1sqVnrVD.$Qi76Enig/FpDS92jEhxsa6fLSZh4KwOMSEqfr8TH8L.'
    hostname: ubuntu
  storage:
    layout:
      name: direct
  kernel-crash-dumps:
    enabled: false
  shutdown: poweroff
```

### 5.1.2. Customizing Autoinstall Configuration

1. **Edit the autoinstall.yaml file** with your specific settings:

```bash
vim autoinstall/autoinstall.yaml
```

2. **Customize the following parameters:**
   - `timezone`: Your timezone (e.g., "America/New_York", "Europe/London")
   - `locale`: Your system locale (e.g., "en_US.UTF-8", "de_DE.UTF-8")
   - `keyboard.layout`: Your keyboard layout (e.g., "us", "de", "fr")
   - `identity.realname`: User's full name
   - `identity.username`: System username
   - `identity.password`: Encrypted password (generate with: `mkpasswd -m yescrypt`)
   - `identity.hostname`: System hostname
   - `storage.layout`: Disk partitioning layout

3. **Generate encrypted password:**

```bash
# install mkpasswd if not available
sudo apt-get install whois

# generate encrypted password
mkpasswd -m yescrypt
```

> [!NOTE]
> The password used in the default `autoinstall.yaml` config for both users `admin` and `user1` is: **password**.

## 5.2. Creating Bootable USB Installation Medium

1. **Download Ubuntu 26.04 LTS Desktop ISO** from the official Ubuntu website.

2. **Create the autoinstall ISO** by adding your customized autoinstall.yaml:

```bash
ISO_FILE="ubuntu-26.04.1-desktop-amd64.iso"

# extract Ubuntu ISO
mkdir -p /tmp/ubuntu-iso /tmp/ubuntu-custom
sudo mount -o loop "${ISO_FILE}" /tmp/ubuntu-iso
cp -rT /tmp/ubuntu-iso /tmp/ubuntu-custom

# add autoinstall configuration
mkdir -p /tmp/ubuntu-custom/autoinstall
cp autoinstall/autoinstall.yaml /tmp/ubuntu-custom/

# copy hardening scripts to ISO
mkdir -p /tmp/ubuntu-custom/hardening
cp *.sh *.conf *.toml *.yaml *.js *.service *.tpl *.desktop hosts debconf-selections.txt /tmp/ubuntu-custom/hardening/

# install xorriso and grub-pc-bin (required for eltorito.img hybrid ISO support)
sudo apt-get install xorriso grub-pc-bin

# derive EFI partition offsets directly from the ISO's MBR partition table
EFI_PARAMS=$(python3 scripts/get_efi_params.py "${ISO_FILE}")
EFI_START_D=$(echo "${EFI_PARAMS}" | cut -d' ' -f1)
EFI_SIZE_D=$(echo "${EFI_PARAMS}" | cut -d' ' -f2)
EFI_END_D=$(( EFI_START_D + EFI_SIZE_D - 1 ))
EFI_START_S=$(( EFI_START_D / 4 ))

# create custom (hybrid) ISO
sudo xorriso \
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
  -o /tmp/ubuntu-26.04-hardened.iso \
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
# find your usb device
lsblk

# write the iso to usb (replace sdx with your usb device)
sudo dd if=/tmp/ubuntu-26.04-hardened.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## 5.3. Post-Installation Hardening

After the automated installation completes:

1. **If using late-commands automation**, the hardening scripts are already in `/opt/hardening/`:

```bash
cd /opt/hardening
```

2. **If not using late-commands**, copy the hardening scripts from the USB or download from the repository:

```bash
# if scripts are on the iso
sudo mount /dev/cdrom /mnt
cp -r /mnt/hardening ~/hardened-ubuntu
cd ~/hardened-ubuntu

# or clone from repository
git clone https://github.com/WEBcodeX1/hardened-ubuntu.git
cd hardened-ubuntu
```

3. **Follow the manual installation steps** starting from chapter 4.2. (edit config.sh) through chapter 4.6. to apply all hardening configurations.

## 5.4. Fully Automated Installation with Late Commands

For a fully automated installation, you can add late-commands to the autoinstall.yaml to run the hardening scripts automatically:

```yaml
autoinstall:
  version: 1
  # ... other configuration ...
  late-commands:
    # copy hardening scripts to /target
    - mkdir -p /target/opt/hardening
    - cp -r /cdrom/hardening/* /target/opt/hardening/
  user-data:
    users:
    # ... users configuration ...
    runcmd:
      # remove gnome initial setup
      - apt-get remove -qy gnome-initial-setup
      # start installer step 1
      - cd /opt/hardening && ./installer-step1.sh
```

> [!NOTE]
> **Important:** Due to the reboot requirement between installation steps and the need for DNS verification, it is recommended to run `installer-step2.sh` and `installer-step3.sh` manually after the initial automated installation and reboot. The hardening scripts will be available in `/opt/hardening/` on the installed system.
