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

## Sample Output (Actual Report from Kali Linux)

### 1. Fast Mode Output (`sudo ./security_checklist.sh --fast`)
```text
====================================================
      LINUX HOST SECURITY AUDITOR & CHECKLIST       
====================================================
Host: kali | Mode: FAST | Date: Saturday 12 December 2026 05:59:44 PM IST

--- 1. ESSENTIAL SYSTEM CHECKS (10 CRITICAL AREAS) ---
[PASS] UFW Firewall is active
[FAIL] IPv4 Forwarding is disabled
[PASS] SYN Flood protection enabled
[FAIL] SSH Root login is disabled
[FAIL] SSH Password auth is disabled
[PASS] No accounts have empty passwords
[PASS] No non-root accounts have UID 0
[PASS] /etc/shadow permissions are secure
[PASS] /etc/passwd permissions are secure (644)
[PASS] Automatic security updates installed

Summary: 7 Passed | 3 Failed
====================================================
```

### 2. Full Mode Output (`sudo ./security_checklist.sh`)
```text
====================================================
      LINUX HOST SECURITY AUDITOR & CHECKLIST       
====================================================
Host: kali | Mode: FULL | Date: Saturday 12 December 2026 06:02:31 PM IST

--- 1. ESSENTIAL SYSTEM CHECKS (10 CRITICAL AREAS) ---
[PASS] UFW Firewall is active
[FAIL] IPv4 Forwarding is disabled
[PASS] SYN Flood protection enabled
[FAIL] SSH Root login is disabled
[FAIL] SSH Password auth is disabled
[PASS] No accounts have empty passwords
[PASS] No non-root accounts have UID 0
[PASS] /etc/shadow permissions are secure
[PASS] /etc/passwd permissions are secure (644)
[PASS] Automatic security updates installed

Summary: 7 Passed | 3 Failed

--- 2. LYNIS DEEP AUDIT RESULTS ---
Hardening Score : 68 / 100
Tests Executed  : 274

[!] High-Priority Warnings:
  - [NETW-2705] Couldn't find 2 responsive nameservers

[+] Top 10 Hardening Suggestions:
  - [DEB-0280] Install libpam-tmpdir to set $TMP and $TMPDIR for PAM sessions
  - [DEB-0810] Install apt-listbugs to display a list of critical bugs prior to each APT installation.
  - [DEB-0811] Install apt-listchanges to display any significant changes prior to any upgrade via APT.
  - [DEB-0831] Install needrestart, alternatively to debian-goodies, so that you can run needrestart after upgrades to determine which daemons are using old versions of libraries and need restarting.
  - [DEB-0880] Copy /etc/fail2ban/jail.conf to jail.local to prevent it being changed by updates.
  - [BOOT-5122] Set a password on GRUB boot loader to prevent altering boot configuration (e.g. boot in single user mode without password)
  - [BOOT-5180] Determine runlevel and services at startup
  - [BOOT-5264] Consider hardening system services
  - [AUTH-9230] Configure password hashing rounds in /etc/login.defs
  - [AUTH-9262] Install a PAM module for password strength testing like pam_cracklib or pam_passwdqc or libpam-passwdqc
====================================================
```

[*] Saved to: security_report_2026-12-12_22-30.txt
```

---

## Disclaimer

This tool is intended strictly for educational purposes and authorized security auditing of systems only.
