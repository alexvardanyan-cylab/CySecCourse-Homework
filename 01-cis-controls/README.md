# 01 - CIS Controls

The [CIS Controls](https://www.cisecurity.org/controls) are a prioritized list of security practices that protect systems against common attacks. The goal of this task is to apply selected safeguards (version 8) to the lab machines with PowerShell, Bash or manual configuration, and then check that they work.

## Progress

| Safeguard | Meaning | Machine | Status |
|---|---|---|---|
| 4.4 | Firewall on servers | DC01 | Done |
| 4.4 | Firewall on servers | lab-server | To do |
| 4.5 | Firewall on end-user devices | ws01 | To do |
| 4.7 | Manage default accounts | DC01 | Partly done |
| 4.7 | Manage default accounts | ws01 | To do |
| 5.2 | Use unique passwords | DC01 | Done |
| 7.3 | Automated operating system updates | DC01 | Configured, no update install seen yet |
| 10.1 | Anti-malware software | ws01 | To do |

## 2026-12-27: Windows Server (DC01)

| Safeguard | Before | After |
|---|---|---|
| 4.4 | Firewall on and inbound blocked, but dropped connections not logged | Dropped connections logged, log size limit raised from 4 MB to 16 MB |
| 4.7 | Guest account already disabled | No change. The built-in Administrator keeps its default name |
| 5.2 | Minimum password length 7 | Minimum password length 14. Complexity and a history of 24 passwords were already on |
| 7.3 | Updates downloaded only | Updates downloaded and installed automatically, daily at 03:00 |

**How:** a VM snapshot was taken first, then [scripts/dc01.cmd](scripts/dc01.cmd) was run inside DC01 as Administrator. The first version used PowerShell cmdlets, but it hung on the firewall step, so the script uses built-in Windows tools (`netsh`, `net`, `reg`, `sc`).

**Check:** the script prints the resulting settings. The password length, update settings and firewall state were checked again after `gpupdate /force` and were still in place.

**Notes**
- The new password length applies the next time each password is changed.
- DC01 has no internet access, so it needs a connection or a local update server (WSUS) to receive updates.
