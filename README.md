# Linux Host Security Auditor (Lynis) & Hardening Checklist

 Read-only Bash security auditing tool built on Linux that combines a custom **Hardening Checklist** (10 essential system security checks) with **Lynis** deep system auditing to evaluate host security posture, calculate a hardening score, and generate an automated, consolidated audit report.

## How It Works (2 Core Parts)

### Overview & Tool Role
- **Host Security Auditor (Lynis):** Uses **Lynis** for deep auditing and provides a Hardening Score, the total number of tests done by it, high-priority warnings, and hardening suggestions that need immediate manual attention and configuration.
- **Hardening Checklist:** Checks the host against a checklist of hardening rules to verify whether they have been applied or not.
- **About Lynis:** An open-source, host-based security auditing and system hardening tool for Linux, macOS, and Unix-based systems. It is a **100% auditing tool only**, though it is called Hardening as well because it gives a hardening score, test counts, high-priority warnings, and suggestions for hardening.

---

### Part 1: The Hardening Checklist (10 Custom Essential Security Checks)

Checks the host against 10 custom essential security checks using Bash and outputs the status of each specific check as either `PASS` or `FAIL`, 
followed by a final summary of passed and failed checks:

1. **Firewall Status (`UFW`):**
   - Checks whether UFW (Uncomplicated Firewall) is active or not on Debian-based systems to manage firewall rules and direct traffic.

2. **IPv4 Packet Forwarding:**
   - Verifies that IPv4 forwarding is disabled (`0` instead of `1`) to prevent attackers from using the machine as a bridge to reach other internal networks.

3. **SYN Flood Protection Enabling:**
   - Verifies that TCP SYN cookies are enabled (`1`) to protect the system from SYN Flood Denial-of-Service (DoS) attacks, where attackers send thousands of 
     fake `SYN` requests per second without sending the final `ACK`, blocking real users from connecting and crashing the service.

4. **SSH Root Login Disabled:**
   - Ensures `PermitRootLogin` is set to `no` in `/etc/ssh/sshd_config` so attackers cannot directly target the known `root@<IP_address>` account over SSH.

5. **SSH Password Authentication Disabled:**
   - Prevents attackers from guessing passwords via brute-force or password-spraying attacks by enforcing SSH key authentication i.e. logging
     only useing keys (public and private keys).
   - Uses `grep` on `/etc/ssh/sshd_config` to confirm `PasswordAuthentication` is disabled (`no`).

6. **No Accounts Have Empty Passwords:**
   - Ensures no user account on the system can be logged into without typing a password at all.
   - Uses `awk` to split `/etc/shadow` into colon-separated columns and checks if the 2nd column (password hash) is empty—flagging 
     any vulnerable username (`{ print $1 }`), or passing (`-z`) if none are found.

7. **No Non-Root Accounts Have `UID 0`:**
   - Since the Linux kernel checks `UID = 0` rather than the username to grant full superuser powers, attackers sometimes create hidden backdoor accounts with `UID = 0`.
   - Uses `awk` to split `/etc/passwd` into columns, checks the 3rd column (`UID = 0`), and verifies that `root` is the only account with `UID 0` (printing `FAIL` if any other account shares `UID 0`).

8. **`/etc/shadow` File Permissions:**
   - Checks that `/etc/shadow` is locked down (`640`, `600`, or `000`) so regular users cannot read password hashes.
   - Uses `stat` to extract the exact octal permission number.

9. **`/etc/passwd` File Permissions:**
   - Checks that `/etc/passwd` is set to `644` so it is only writable by `root`.
   - Uses `stat` to verify the exact octal permission number.

10. **Automatic Security Updates Installed:**
    - Verifies via `dpkg` whether `unattended-upgrades` (for Debian-based systems) is installed so critical security patches apply automatically.

---

### Part 2: Host Security Auditor (Lynis)
Lynis is used for deep auditing : 
              
1. **Silent Execution (`--quick --quiet`):**
   - In `full` mode, runs `lynis audit system --quick --quiet` to execute a non-interactive, read-only OS scan in the background without interrupting 
     the user's terminal with raw output lines.

2. **Data Extraction (`/var/log/lynis-report.dat`):**
     Lynis saves the scan results to /var/log/lynis-report.dat

     - **Hardening Score / Index (`hardening_index`):** Shows the overall security status of the system.
     - **Number of Tests Executed (`lynis_tests_done`):** Shows the total number of tests Lynis completed.
     - **High-Priority Warnings (`warning[]`):** Lists warnings that need immediate attention and manual hardening.
     - **Top 10 Suggestions (`suggestion[]`):** Extracts the top 10 hardening suggestions from the report.

---

## Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd linux-host-security-auditor-Lynis--and-hardening-checklist
   ```

2. **Install Lynis (Debian / Ubuntu / Kali):**
   ```bash
   sudo apt update && sudo apt install -y lynis
   ```

3. **Make the script executable:**
   ```bash
   chmod +x security_checklist.sh
   ```

---

## Usage

Run the script with root privileges (`sudo`) so it can inspect `/etc/shadow` and execute Lynis system checks:

- **Full Mode (10 Custom Security Checks + Lynis Deep Auditing):**
  ```bash
  sudo ./security_checklist.sh
  ```

- **Fast Mode (10 Custom Security Checks Only):**
  ```bash
  sudo ./security_checklist.sh --fast
  ```

- **Help Menu:**
  ```bash
  ./security_checklist.sh --help
  ```

Once complete, view the generated timestamped report:
```bash
cat security_report_YYYY-MM-DD_HH-MM.txt
```

---

## Sample Output (Anonymized)

```text
[*] Running Lynis deep system audit (~25 seconds)...
====================================================
      LINUX HOST SECURITY AUDITOR & CHECKLIST       
====================================================
Host: kali-linux | Mode: FULL | Date: Sat Dec 12 22:30:10 IST 2026

--- 1. ESSENTIAL SYSTEM CHECKS (10 CRITICAL AREAS) ---
[FAIL] UFW Firewall is active
[PASS] IP Forwarding is disabled
[PASS] SYN Flood protection enabled
[PASS] SSH Root login is disabled
[FAIL] SSH Password auth is disabled
[PASS] No accounts have empty passwords
[PASS] No non-root accounts have UID 0
[PASS] /etc/shadow permissions are secure
[PASS] /etc/passwd permissions are secure (644)
[FAIL] Automatic security updates installed

Summary: 7 Passed | 3 Failed

--- 2. LYNIS DEEP AUDIT RESULTS ---
Hardening Score : 64 / 100
Tests Executed  : 248

[!] High-Priority Warnings:
  - [FIRE-4512] iptables module(s) loaded, but no rules active

[+] Top 10 Hardening Suggestions:
  - [BOOT-5122] Set a password on GRUB boot loader to prevent altering boot options
  - [KRNL-6000] One or more sysctl values differ from the scan profile and could be tweaked
  - [AUTH-9286] Configure minimum password age in /etc/login.defs
  - [AUTH-9286] Configure maximum password age in /etc/login.defs
  - [AUTH-9328] Default umask in /etc/login.defs could be more strict like 027
  - [FILE-6310] To decrease the impact of a full /home file system, place /home on a separate partition
  - [FILE-6310] To decrease the impact of a full /tmp file system, place /tmp on a separate partition
  - [STRG-1840] Disable drivers like USB storage when not used, to prevent unauthorized storage or data theft
  - [PKGS-7392] Install debsums utility for the verification of packages with known good database
  - [SSH-7408] Consider hardening SSH configuration
====================================================

[*] Saved to: security_report_2026-12-12_22-30.txt
```

---

## Disclaimer

This tool is intended strictly for educational purposes and authorized security auditing of systems only.
