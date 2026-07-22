# Deployment Order
1. Apply `Set-TeamsQoS-PolicyBaseline.ps1` via GPO/Intune to mark Teams UDP packets with DSCP EF/AF41.
2. Apply `branch-access-sw-trust-dscp.cfg` and `branch-wan-rtr-qos-llq.cfg` on Cisco switches/routers so markings are preserved and prioritized.
3. Apply `branch-sdwan-m365-breakout.conf` on FortiGate—note `certificate-inspection` (never Deep SSL Inspection) on Microsoft 365 endpoints per Microsoft official networking guidelines.
