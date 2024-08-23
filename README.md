# Multi-Branch Microsoft 365 Optimization: FortiGate SD-WAN + Cisco QoS + Teams

End-to-end branch connectivity architecture engineered to eliminate Microsoft Teams call jitter and Exchange/SharePoint slowdowns by combining **Microsoft 365 / Teams Windows QoS DSCP Marking**, **Fortinet FortiGate SD-WAN ISDB Direct Local Breakout & Performance SLAs**, and **Cisco IOS-XE QoS (LLQ/CBWFQ) & VLAN Segmentation**.

Backhauling Microsoft 365 traffic over HQ IPsec tunnels saturates HQ internet links and adds 40–90 ms of unnecessary latency. This blueprint routes M365/Teams traffic directly out of the best-performing local branch ISP while keeping internal ERP/AD traffic encrypted over the HQ IPsec overlay.

## Reference Architecture

![M365 SD-WAN QoS Architecture](docs/images/architecture.png)

## Implementation Workflow

![M365 SD-WAN Rollout](docs/images/deployment-flow.png)

## End-to-End QoS Marking Standard (Microsoft -> Cisco -> FortiGate)

| Application Traffic | Ports / Protocol | DSCP Marking | Cisco Queue Policy | FortiGate SD-WAN Path |
| :--- | :--- | :--- | :--- | :--- |
| Microsoft Teams Audio | UDP `50000–50019` | `EF (46)` | Priority LLQ (20%) | Direct Local ISP (Lowest Jitter) |
| Microsoft Teams Video | UDP `50020–50039` | `AF41 (34)` | Guaranteed BW (15%) | Direct Local ISP (Lowest Loss) |
| Exchange / SharePoint / OneDrive | TCP `443` | `AF21 (18)` | Assured BW (25%) | Direct Local ISP (SSL-Inspect Exempt) |
| HQ ERP / SQL / AD DS | TCP `443, 1433, 636` | `AF21 (18)` | Assured BW (25%) | IPsec Overlay to HQ |

## Repository Structure

```text
multibranch-m365-sdwan-fortigate-cisco-qos/
├── microsoft-365-qos/
│   ├── Set-TeamsQoS-PolicyBaseline.ps1      # Creates Windows GPO QoS rules for Teams Audio/Video/Sharing
│   └── Test-M365EndpointConnectivity.ps1    # Measures latency/reachability to M365 & Teams edge endpoints
├── fortinet-fortigate/
│   ├── branch-sdwan-m365-breakout.conf      # ISDB M365 rules, Performance SLA probes & SSL inspection bypass
│   └── hq-ipsec-overlay-fallback.conf       # IPsec tunnel to HQ for ERP/AD traffic with SLA failover
├── cisco-networking/
│   ├── branch-wan-rtr-qos-llq.cfg           # Cisco ISR/C8000 QoS Class-Maps, LLQ/CBWFQ & Shaper
│   └── branch-access-sw-trust-dscp.cfg      # Catalyst Switch trusting DSCP from endpoints on User VLAN
└── docs/
    ├── deployment-guide.md
    └── verification-and-troubleshooting.md
```

## Real-World Enterprise Context (Saudi Arabia & Egypt)

End-to-end multi-vendor enterprise blueprint integrating Microsoft (Azure / Entra ID / AD CS / Intune / M365) with Fortinet FortiGate HA perimeter/SD-WAN and Cisco Catalyst/Edge switching & routing—reflecting real KSA & Egypt corporate infrastructure.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Microsoft Stack** | Azure Subscription (UAE North/West Europe), Entra ID P1/P2, Windows Server 2022 AD/NPS/PKI |
| **Fortinet Stack** | FortiGate HA pair (FortiOS 7.2/7.4) with SD-WAN, IPsec, SAML/LDAPS/FSSO |
| **Cisco Stack** | Cisco Catalyst 9500/9300 (IOS-XE 17.9+) for Core OSPF/HSRP, 802.1X NAC, QoS, L2 Security |
| **Ports** | TCP 443 (Azure/SAML), UDP 500/4500 (IPsec), TCP 179 (BGP), TCP 636 (LDAPS), UDP 1812/1813 (RADIUS) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/multibranch-m365-sdwan-fortigate-cisco-qos.git
   cd multibranch-m365-sdwan-fortigate-cisco-qos
   ```
2. **Stage & Apply Network/Firewall Configurations:**
   Take a full configuration backup first, update site IPs/ASNs/PSKs in `cisco-networking/branch-access-sw-trust-dscp.cfg`, `cisco-networking/branch-wan-rtr-qos-llq.cfg`, `fortinet-fortigate/branch-sdwan-m365-breakout.conf`, and apply during the Friday 02:00–05:00 maintenance window.
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\microsoft-365-qos\Set-TeamsQoS-PolicyBaseline.ps1
   .\microsoft-365-qos\Test-M365EndpointConnectivity.ps1
   ```

## Post-Deployment Verification Commands

```bash
Azure/Windows: Verify Bicep what-if/deployment, AD/Entra sync, and PowerShell audit scripts
FortiGate: get router info bgp summary && diagnose vpn ike gateway list && diagnose sys sdwan health-check
Cisco: show ip ospf neighbor && show authentication sessions && show policy-map interface
```

## Deployment Gotchas & Lessons Learned

- Bypass SSL deep inspection for Microsoft 365 Optimize-category endpoints via FortiGate ISDB rules; inspecting Teams media streams adds jitter and breaks certificate-pinned desktop clients.

## KSA & Egypt Multi-Site Topology & IP Plan

![multibranch-m365-sdwan-fortigate-cisco-qos Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
