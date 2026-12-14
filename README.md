<div align="center">

<br>

### Enterprise Network Design · Ansible Automation · Zabbix Monitoring

<br>

[![Ansible](https://img.shields.io/badge/Ansible-2.17-EE0000?style=for-the-badge&logo=ansible&logoColor=white)](https://www.ansible.com/)
[![Zabbix](https://img.shields.io/badge/Zabbix-6.4-CC0000?style=for-the-badge&logo=zabbix&logoColor=white)](https://www.zabbix.com/)
[![Docker](https://img.shields.io/badge/Docker-29.2-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Cisco IOS](https://img.shields.io/badge/Cisco_IOL-15.4.1-1BA0D7?style=for-the-badge&logo=cisco&logoColor=white)](https://www.cisco.com/)
[![Python](https://img.shields.io/badge/Python-3.10.4-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![GNS3](https://img.shields.io/badge/GNS3-2.2.54-FF6D00?style=for-the-badge&logo=gnome&logoColor=white)](https://www.gns3.com/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](https://ubuntu.com/)

<br>

> **An Integrated Framework for Network Design, Targeted Automation of Operational Scenarios with Ansible,**
> **and Monitoring Deployment with Zabbix in a Small-Scale Environment**

<br>

**Daniel Saynov**
CCNA Certification Portfolio · Network Engineering Practice · 2026

<br>

[Ansible Playbooks](ansible/playbooks/) &nbsp;·&nbsp;
[Monitoring Stack](monitoring/) &nbsp;·&nbsp;
[Quick Start](#-quick-start)

<br>

</div>

---

## Table of Contents

- [Overview](#-overview)
- [Network Architecture](#-network-architecture)
- [Three-Phase DevOps Network Pipeline](#-three-phase-automated-pipeline)
- [Technology Stack](#-technology-stack)
- [Repository Structure](#-repository-structure)
- [Implementation Highlights](#-implementation-highlights)
- [Reliability Automation](#-reliability-automation)
- [Quick Start](#-quick-start)
- [Results & KPIs](#-results--kpis)
- [Key Innovations](#-key-innovations)
- [Screenshots](#-screenshots)

---

## Overview

This repository contains the complete implementation of a **DevOps Network pipeline** for enterprise network management — a hands-on portfolio project demonstrating CCNA-level network engineering competency to prospective employers and as a personal knowledge-validation exercise.

The project shows that the foundational principles of DevOps — **declarative configuration, version control, idempotency, and continuous observability** — can be applied directly to a conventional Cisco-based hierarchical network, without the need for SDN controllers, proprietary tooling, or costly licensing.

The project spans three closely linked phases:

| Phase | Focus | Primary Tool | Core Outcome |
|:-----:|-------|:------------:|-------------|
| **I** | Hierarchical Network Design & Build-Out | GNS3 + Cisco IOL | Stable three-tier topology with complete VLAN segregation and inter-VLAN forwarding |
| **II** | Configuration Automation | Ansible | Five idempotent playbooks covering backup, uniformity, VLANs, security hardening, and SNMP readiness |
| **III** | Centralized Monitoring & Visibility | Zabbix 6.4 + Docker | Containerized monitoring suite with proactive alerting, LLD, live network maps, and 6-level severity classification |

---

## Network Architecture

```
                         NETWORK TOPOLOGY
                  ─────────────────────────────

                              ┌──────────────┐
                              │   INTERNET   │
                              └──────┬───────┘
                                     │
                              VMnet8 (NAT)
                           192.168.33.2
                                     │
                    ┌────────────────▼────────────────┐
                    │           R1 - ROUTER           │
                    │─────────────────────────────────│
                    │  Role       : Core / Edge       │
                    │  Services   : NAT / PAT         │
                    │  Fa0/0      : 192.168.33.x      │
                    │  Eth1/0     : 192.168.10.254    │
                    └────────────────┬────────────────┘
                                     │
                              Layer 3 Routing
                                     │
          ┌──────────────────────────▼──────────────────────────┐
          │                  swDistribution                     │
          │              LAYER 3 DISTRIBUTION                   │
          │─────────────────────────────────────────────────────│
          │                                                     │
          │   VLAN 10  │ Management     │ SVI: 192.168.10.1     │
          │   VLAN 40  │ Education      │ SVI: 192.168.40.1     │
          │   VLAN 50  │ Technical      │ SVI: 192.168.50.1     │
          │   VLAN 99  │ Native VLAN    │                       │
          │                                                     │
          └───────────────┬───────────────────┬─────────────────┘
                          │                   │
                    802.1Q TRUNK        802.1Q TRUNK
                          │                   │
             ┌────────────▼────────┐ ┌────────▼─────────────┐
             │       swEdu         │ │        swTech        │
             │─────────────────────│ │──────────────────────│
             │   ACCESS SWITCH     │ │    ACCESS SWITCH     │
             │   VLAN 40           │ │    VLAN 50           │
             │   Management VLAN 10│ │    Management VLAN 10│
             └────────────┬────────┘ └────────┬─────────────┘
                          │                   │
                ┌─────────▼────────┐ ┌────────▼─────────┐
                │   EDUCATION LAN  │ │  TECHNICAL LAN   │
                │──────────────────│ │──────────────────│
                │                  │ │                  │
                │  PC4  PC3  PC2   │ │  PC8  PC7  PC6   │
                │       PC12       │ │       PC5        │
                │                  │ │                  │
                │ 192.168.40.0/24  │ │ 192.168.50.0/24  │
                │    VLAN 40       │ │    VLAN 50       │
                │                  │ │                  │
                │ DHCP via Win2022 │ │ DHCP via Win2022 │
                └──────────────────┘ └──────────────────┘


  ╔══════════════════════════════════════════════════════════════╗
  ║             VLAN 10 - MANAGEMENT BACKBONE                    ║
  ║                                                              ║
  ║   192.168.10.0/24                                            ║
  ║                                                              ║
  ║   ┌──────────────────────────┐  ┌──────────────────────────┐ ║
  ║   │   UBUNTU SERVER 22.04    │  │  WINDOWS SERVER 2022     │ ║
  ║   │──────────────────────────│  │──────────────────────────│ ║
  ║   │   IP: 192.168.10.20      │  │  IP: 192.168.10.10       │ ║
  ║   │                          │  │                          │ ║
  ║   │   ANSIBLE 2.17           │  │  DHCP SERVER             │ ║
  ║   │   Control Node           │  │                          │ ║
  ║   │                          │  │  DNS SERVER              │ ║
  ║   │   DOCKER 29.2            │  │                          │ ║
  ║   │      │                   │  │                          │ ║
  ║   │      ├── ZABBIX 6        │  │                          │ ║
  ║   │      ├── POSTGRESQL      │  │                          │ ║
  ║   │      └── NGINX           │  │                          │ ║
  ║   │                          │  │                          │ ║
  ║   └──────────────────────────┘  └──────────────────────────┘ ║
  ║                                                              ║
  ║   MONITORING                                                 ║
  ║   ──────────                                                 ║
  ║                                                              ║
  ║   Zabbix Server                                              ║
  ║       │                                                      ║
  ║       └──── SNMP Monitoring (VLAN 10)                        ║
  ║                  │                                           ║
  ║                  ├── R1                                      ║
  ║                  ├── swDistribution                          ║
  ║                  ├── swEdu                                   ║
  ║                  └── swTech                                  ║
  ║                                                              ║
  ╚══════════════════════════════════════════════════════════════╝


  ───────────────────────────────────────────────────────────────
                         NETWORK LEGEND
  ───────────────────────────────────────────────────────────────

    WAN          Internet connectivity through NAT
    L3           Layer 3 routing
    802.1Q       VLAN trunk connection
    VLAN 10      Management infrastructure
    VLAN 40      Education department
    VLAN 50      Technical department
    VLAN 99      Native VLAN
    SNMP         Network monitoring
    DHCP         Dynamic IP address assignment
    DNS          Name resolution
  ───────────────────────────────────────────────────────────────
```

---

## Three-Phase DevOps Network Pipeline

```mermaid
flowchart TD
    subgraph PH1["PHASE I — Foundation"]
        direction LR
        A1[Topology\nDesign] --> A2[VLAN\nSegregation]
        A2 --> A3[Inter-VLAN\nForwarding SVIs]
        A3 --> A4[NAT/PAT\nEdge Routing]
        A4 --> A5[DHCP + DNS\nWin Server 2022]
    end

    subgraph PH2["PHASE II — Automation"]
        direction LR
        B0[Ansible\nControl Node] --> B1[1 Backup\nTimestamped]
        B1 --> B2[2 Standardize\nBanner + Encrypt]
        B2 --> B3[3 VLANs\nData-Driven Loop]
        B3 --> B4[4 Security\nAttack-Surface Reduction]
        B4 --> B5[5 SNMP Prep\nZabbix Bridge]
    end

    subgraph PH3["PHASE III — Observability"]
        direction LR
        C0[Zabbix 6.4\nDocker Stack] --> C1[SNMP\nPolling]
        C1 --> C2[LLD Auto\nDiscovery]
        C2 --> C3[Trigger +\nHysteresis]
        C3 --> C4[Dashboard\nColor-Coded Alerts]
        C4 --> C5[Network Map\nLive Bandwidth]
    end

    PH1 -->|"Stable\nTopology"| PH2
    PH2 -->|"SNMP-Ready\nDevices"| PH3

    style PH1 fill:#1a3a5c,color:#ffffff,stroke:#2980b9
    style PH2 fill:#5c1a1a,color:#ffffff,stroke:#c0392b
    style PH3 fill:#1a4a2e,color:#ffffff,stroke:#27ae60
```

---

## Technology Stack

| Category | Technology | Version | Purpose |
|----------|-----------|:-------:|---------|
| **Emulation** | GNS3 | 2.x | Full network testbed with real IOS |
| **Network OS** | Cisco IOL (IOS-on-Linux) | 15.x | L2/L3 switches + edge router |
| **Automation** | Ansible | 2.17 | Agentless configuration management |
| **SSH Transport** | `network_cli` + libssh (`ansible-pylibssh`) | — | Persistent SSH sessions to Cisco IOS |
| **Monitoring** | Zabbix Server | 6.4 | SNMP polling, triggers, alerting |
| **Database** | PostgreSQL | 13 | Zabbix history & trends backend |
| **Web UI** | Nginx + PHP | — | Zabbix frontend |
| **Containers** | Docker + Compose | 29.2 | Full Zabbix stack deployment |
| **Control Node OS** | Ubuntu Server | 22.04 LTS | Ansible + Docker host |
| **Services OS** | Windows Server | 2022 | DHCP, DNS |
| **Monitoring Protocol** | SNMPv2c | — | Telemetry transport layer |
| **Version Control** | Git | — | Infrastructure-as-Code backbone |

---

## Repository Structure

```
automated-enterprise-network/
│
├── 📄  README.md                          ← You are here
│
├── 📂  ansible/
│   ├── inventory.ini                      ← Device groups & connection variables
│   ├── ansible.cfg                        ← Control node defaults
│   └── playbooks/
│       ├── 1_backup.yml                   ← Timestamped config backup to local disk
│       ├── 2_standardize.yml              ← MOTD, password encryption, DNS
│       ├── 3_vlan.yml                     ← Data-driven VLAN provisioning (VTP transparent)
│       ├── 4_security.yml                 ← Attack-surface reduction (SSH, VTY, CDP, HTTP)
│       ├── 5_monitoring_prep.yml          ← SNMP community for Zabbix integration
│       └── heal_interface.yml             ← Self-healing: targeted `no shutdown` remediation
│
├── 📜  backup.sh                      ← Cron wrapper for automated nightly backup
│
├── 📂  monitoring/
│   ├── docker-compose.yml                 ← Full Zabbix 6.4 stack (server + web + PostgreSQL)
│
├── 📂  docs/
│   ├── Project-Report.pdf                 ← Full project documentation
│   └── ip-addressing.md                   ← IP plan, VLAN table, and device roles
│
└── 📂  screenshots/
    ├── topology.png                       ← GNS3 network topology
    ├── zabbix_dashboard.png               ← Live monitoring dashboard
    ├── zabbix_network_map.png             ← Interactive network map with live bandwidth
    ├── zabbix_triggers.jpg                ← Configured trigger list
    └── ansible_playrecap.jpg              ← Ansible execution output
```

---

## Implementation Highlights

### Five-Playbook Ansible Pipeline

Each playbook is a **single-purpose, idempotent unit**.
The full pipeline can be re-run safely at any time — no unintended changes, no surprises.

<details>
<summary><b>Scenario 1 — Dynamic Timestamped Backup</b></summary>

```yaml
# Creates a timestamped folder, saves each device's running-config locally
- name: Get Date
  ansible.builtin.command: date +%Y-%m-%d_%H-%M
  register: date_var
  delegate_to: localhost

- name: Save Config to Timestamped File
  ansible.builtin.copy:
    content: "{{ config_output.stdout[0] }}"
    dest: "./backups/{{ date_var.stdout }}/{{ inventory_hostname }}.txt"
  delegate_to: localhost
```
</details>

<details>
<summary><b>Scenario 2 — Uniform Security Baseline</b></summary>

```yaml
# Applies a consistent banner, encrypts all plaintext passwords, and
# points all devices at the same DNS resolver — one playbook, all devices.
- name: Set login Warning Banner
  cisco.ios.ios_banner:
    banner: motd
    text: |
      #################################################
      #         WARNING: AUTHORIZED ACCESS ONLY       #
      #   All activity on this device is monitored.   #
      #       Disconnect IMMEDIATELY if unsure!       #
      #################################################
    state: present
  notify: save_config

- name: Encrypt Clear-text Passwords
  cisco.ios.ios_config:
    lines:
      - service password-encryption
  notify: save_config
```
</details>

<details>
<summary><b>Scenario 3 — Data-Driven VLAN Provisioning</b></summary>

```yaml
# To add or remove a VLAN: edit only the vars block — zero logic change needed
vars:
  my_vlans:
    - { id: 10, name: mgmt  }
    - { id: 40, name: edu   }
    - { id: 50, name: tech  }
    - { id: 99, name: native }

tasks:
  - name: Create and Name VLANs
    cisco.ios.ios_config:
      parents: vlan {{ item.id }}
      lines:  [ name {{ item.name }} ]
    loop: "{{ my_vlans }}"
    notify: save_config
```
</details>

<details>
<summary><b>Idempotency Guard — Only Write to NVRAM When Something Changed</b></summary>

```yaml
# Each config task notifies the handler; the handler fires only if
# at least one task actually changed the device.
handlers:
  - name: save_config
    cisco.ios.ios_config:
      save_when: always
```
</details>

---

### Containerized Zabbix Stack

One command boots the entire monitoring platform:

```bash
cd monitoring/
docker compose up -d
```

Three containers, one bridge network, zero dependency conflicts:

```
postgres-server   ←→   zabbix-server   ←→   zabbix-web
 PostgreSQL 13       Zabbix 6.4            Nginx + PHP
(persistent vol)     (port 10051)           (port 8080)
```

**Monitoring capabilities deployed in this project:**

| Capability | Details |
|-----------|---------| 
| 🟢 SNMP Polling | All 4 Cisco devices via `Cisco IOS by SNMP` template |
| 🔍 Low-Level Discovery (LLD) | Auto-detects switch interfaces — no manual item creation |
| 🔔 Trigger + Hysteresis | Separate ON/OFF thresholds — eliminates alert flapping |
| 🚨 6-Level Severity | Not Classified → Information → Warning → Average → High → Disaster |
| 🗺️ Live Network Map | Interactive topology with real-time bandwidth via expression macros |
| 📈 History & Trends | 90-day raw history · 365-day aggregated trends |
| 🖥️ Dashboard Alerting | Color-coded event display on centralized Zabbix dashboard |

---

### Ansible → Zabbix Integration Bridge

Playbook 5 (`5_monitoring_prep.yml`) is the architectural bridge between Phase II and Phase III.
It configures SNMP uniformly across all devices so that the moment Zabbix starts, polling works immediately — **zero manual switch interaction**.

```
┌──────────────────────────────────────────────────────────┐
│   Phase II ends with 5_monitoring_prep.yml               │
│                                                          │
│   Ansible ──► All switches: SNMP community configured    │
│                                                          │
│   Phase III begins:                                      │
│                                                          │
│   docker compose up -d ──► Zabbix starts polling ✅     │
└──────────────────────────────────────────────────────────┘
```

---

## Reliability Automation

Beyond the three-phase pipeline outlined in the project report, the deployed network runs two reliability mechanisms built on Zabbix and Ansible: a closed-loop self-healing flow (Zabbix trigger → targeted Ansible remediation) and a scheduled backup that Zabbix independently verifies. Full implementation details and verification evidence: [`CHANGES.md`](CHANGES.md).

### Self-Healing Interface Recovery

Zabbix polls interface state via SNMP every 10 seconds. On failure, it automatically fires a targeted Ansible playbook that restores the interface — no manual intervention.

<p align="center">
  <img src="screenshots/self_healing_flow.png" alt="Self-Healing Flow" width="420">
</p>

**Design note:** the fault-injection target is `Fa0/0` (WAN-facing) — deliberately *not* `Eth1/0`, which carries the Ansible Controller's own management path to the router. Healing the link that the healing automation itself depends on would be a dead end.

```yaml
# heal_interface.yml — scoped to one parameterized action, nothing broader
- name: Self-Healing - Restore Specific Interface
  hosts: "{{ target_host }}"
  gather_facts: false
  tasks:
    - name: Bring interface back up
      cisco.ios.ios_config:
        lines:
          - no shutdown
        parents: "interface {{ target_interface }}"
```

| Zabbix Object | Configuration |
|---|---|
| Item | `ifOperStatus.1` via SNMP, 10s interval |
| Trigger | `last(/Router1/ifOperStatus.1)=2` · Severity: Disaster |
| Action | Runs `heal_interface.yml` on the Ansible Controller host |

### Verified Nightly Backups

`1_backup.yml` is scheduled via `cron`, and a second, independent Zabbix check confirms a fresh backup actually landed on disk — so a silent failure doesn't go unnoticed.

```
cron (21:00 daily) ──► backup.sh ──► 1_backup.yml ──► playbooks/backups/<date>/
                                                                  │
                                                   Zabbix UserParameter polls age
                                                   of the most recent backup folder
                                                                  │
                                                   Trigger fires if backup > 25h old
```

| Zabbix Object | Configuration |
|---|---|
| Item | `backup.age` (seconds since last backup folder) |
| Trigger | `last(/Ubuntu-server/backup.age)>90000` · Severity: Warning |

---

## Quick Start

> ⚠️ **Important:** This project runs on **Cisco IOL images**, which are Cisco-proprietary and not included in this repository. You need a valid GNS3 setup with IOL images to reproduce the network environment. The Ansible and Docker components are fully open-source and portable.

### Prerequisites

- GNS3 ≥ 2.x with Cisco IOL L2 and L3 images
- Ubuntu Server 22.04 LTS VM connected to the GNS3 topology
- Docker 24+ with the Docker Compose plugin installed on the Ubuntu VM
- Python 3.10+ and pip

### Step 1 — Clone the Repository

```bash
git clone https://github.com/lightningcpu/automated-enterprise-network.git
cd automated-enterprise-network
```

### Step 2 — Install Ansible and Dependencies

```bash
sudo apt update && sudo apt install -y python3-pip
pip install ansible ansible-pylibssh
```

> Ansible 2.17 was used in the lab. Installing via `pip` is recommended because the `ansible` package in Ubuntu 22.04's APT repositories is much older.

### Step 3 — Configure Your Inventory

Edit `ansible/inventory.ini` and set the correct IP addresses for your GNS3 devices.

> **Security note:** Credentials are stored in plaintext for lab purposes only. For production, use Ansible Vault:
> ```bash
> ansible-vault encrypt_string 'your_password' --name 'ansible_password'
> ```

### Step 4 — Verify Device Connectivity

```bash
ansible -i ansible/inventory.ini network_devices -m ios_command -a "commands='show version'"
```

### Step 5 — Run the Full Automation Pipeline

```bash
ansible-playbook -i ansible/inventory.ini ansible/playbooks/1_backup.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/2_standardize.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/3_vlan.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/4_security.yml
ansible-playbook -i ansible/inventory.ini ansible/playbooks/5_monitoring_prep.yml
```

### Step 6 — Deploy the Zabbix Monitoring Stack

```bash
# Deploy the full Zabbix stack
cd monitoring/
docker compose up -d

# Zabbix web UI
# URL:      http://192.168.10.20:8080
# Username: Admin
# Password: zabbix   (default — change it after the first login)
```

After login: go to **Data collection → Hosts**, create a host for each Cisco device with an SNMP interface (IP addresses as shown in the Network Architecture section), set the `{$SNMP_COMMUNITY}` macro to the community configured by playbook 5, and attach the `Cisco IOS by SNMP` template. Polling starts as soon as the host is created.

---

## Results & KPIs

| Metric | Traditional CLI | This DevOps Network Pipeline | Change |
|--------|:--------------:|:-----------------------:|:------:|
| Config deployment time | Minutes, sequential | Seconds, parallel | ✅ |
| Configuration drift | Undetected until failure | Eliminated for enforced parameters | ✅ |
| MTTD | Hours (user reports) | Seconds (Zabbix trigger) | ✅ |
| Human error surface | Every CLI session | Reduced to near zero | ✅ |
| Monitoring license cost | High (SolarWinds/PRTG) | **Zero** (open-source) | ↓ 100% |
| Stack re-deployment | Days (manual reinstall) | `docker compose up -d` | ✅ |
| Audit trail | None | Full Git history | ✅ |
| Rollback capability | Manual CLI reversal | `git revert` + re-run | ✅ |
| Interface fault remediation | Manual, ~45s (lab-measured) | Automatic, ~10s (lab-measured) | ↓ ~78% |
| Backup integrity | Assumed (unverified) | Independently verified via Zabbix | ✅ |

---

## Key Innovations


### 2 — DevOps Network on Legacy Hardware — No SDN Dependency

The complete DevOps lifecycle — IaC, version control, idempotency, and continuous observability — is demonstrated here on **conventional Cisco IOS-based switching hardware**, not cloud-native or SDN environments. No proprietary controller. No NMS license. No vendor lock-in.

---

### 3 — Automation-Led Monitoring Bootstrap

Playbook 5 pre-configures SNMP on every device before Zabbix even starts. The result: zero manual switch interaction after `docker compose up -d`. The monitoring system comes online with full visibility already in place.

---

### 4 — Live Network Map with Expression Macros

Zabbix 6.x expression macros were configured on network map links to display real-time bandwidth. For example, the link label on swEdu was set to:

```
In:  {?last(/swEdu/net.if.in[ifHCInOctets.1])}
Out: {?last(/swEdu/net.if.out[ifHCOutOctets.1])}
```

This turns the static topology graphic into a live operational dashboard — traffic bottlenecks apparent at a glance.

---

## Screenshots

### Network Topology (GNS3)
![Topology](screenshots/topology.png)

### Zabbix Dashboard
![Dashboard](screenshots/zabbix_dashboard.png)

### Live Network Map
![Network Map](screenshots/zabbix_network_map.png)

### Configured Triggers
![Triggers](screenshots/zabbix_triggers.jpg)

### Ansible — Play Recap
![Ansible](screenshots/ansible_playrecap.jpg)

---

<div align="center">

**Daniel Saynov**

</div>

<div align="center">

`Cisco IOS` · `Ansible` · `Zabbix` · `Docker` · `PostgreSQL` · `GNS3` · `Python` · `Ubuntu`

</div>