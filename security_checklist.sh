#!/bin/bash
                                            #LINUX HOST SECURITY AUDITOR ( LYNIS ) & HARDENING CHECKLIST

MODE="full"                               
case "$1" in
    --fast) MODE="fast" ;;
    --help|-h)
        echo "Usage: sudo ./security_checklist.sh [--fast | --help]"
        echo "  (no flags)  Run 10 custom checks + full Lynis system audit" #If user does not type any flag while executing the script , it runs custom security checks + Lynis auditing
        echo "  --fast      Run only the 10 instant custom security checks" #If user types --fast flag in command while executing the script , it runs only 10 custom security checks
        exit 0
        ;;
    "") ;;
    *) echo "Unknown option: $1 (use --help)"; exit 1 ;;
esac


[[ $EUID -ne 0 ]] && echo "[-] Run with sudo." && exit 1 #Stops the script, if user doesn't run it with sudo, by checking Effective User ID=0 or not
if [[ "$MODE" == "full" ]] && ! command -v lynis &>/dev/null; then     #Checks whether Lynis tool is installed or not
    echo "[-] Install Lynis first: sudo apt install lynis" && exit 1
fi

REPORT="security_report_$(date +%F_%H-%M).txt"
PASS=0; FAIL=0

check() {
    if bash -c "$2" &>/dev/null; then
        echo "[PASS] $1"; ((PASS++))
    else
        echo "[FAIL] $1"; ((FAIL++))
    fi
}

[[ "$MODE" == "full" ]] && echo "[*] Running Lynis deep system audit (~25 seconds)..." && lynis audit system --quick --quiet


# Generate Report
{
    echo "===================================================="
    echo "      LINUX HOST SECURITY AUDITOR & CHECKLIST       "
    echo "===================================================="
    echo "Host: $(hostname) | Mode: ${MODE^^} | Date: $(date)"
    echo ""

    echo "--- 1. ESSENTIAL SYSTEM CHECKS (10 CRITICAL AREAS) ---"
    check "UFW Firewall is active"                    "ufw status | grep -q 'Status: active'"  #Checks whether ufw (uncomplicated firewall) is active or not
                                                       #ufw is a tool for debian-based systems to manage firewall rules .
                                             
    check "IPv4 Forwarding is disabled"                 "[[ \$(sysctl -n net.ipv4.ip_forward) -eq 0 ]]" #Checks IPv4 forwarding is disabled(set to 0) or not
                                                        #Prevents attackers from using your machine as a router(bridge) to reach other internal networks

    check "SYN Flood protection enabled"              "[[ \$(sysctl -n net.ipv4.tcp_syncookies) -eq 1 ]]" #Checks if SYN-Flood protection is enabled(set to  1) or not
                                                      #Prevents the system from SYN Flood attack & crashing (type of DoS attack)

    check "SSH Root login is disabled"                "grep -Eq '^PermitRootLogin\s+no' /etc/ssh/sshd_config"
    #Goes to SSH configuration file & checks whether PermitRootLogin is set to 'no' or not 

    check "SSH Password auth is disabled"             "grep -Eq '^PasswordAuthentication\s+no' /etc/ssh/sshd_config"
    #Goes to SSH configuration file & checks whether PasswordAuthentication is set to 'no' or not
    #This makes sure that a user logs in using cryptographic keys rather than using password .

    check "No accounts have empty passwords"          "[[ -z \$(awk -F: '(\$2 == \"\") {print \$1}' /etc/shadow) ]]"
    #Checks /etc/shadow file to ensure no accounts have empty passwords
 
    check "No non-root accounts have UID 0"           "[[ \$(awk -F: '(\$3 == 0) {print \$1}' /etc/passwd) == 'root' ]]"
    #Scans /etc/passwd file to confirm no hidden backdoor accounts has UID=0 (superuser privileges) with root.
 
    check "/etc/shadow permissions are secure"        "[[ \$(stat -c '%a' /etc/shadow) =~ ^(640|600|000)$ ]]"
    #Checks  that /etc/shadow (password hashes) is locked down (640, 600, or 000) using stat command ( displays the file status by pulling octal 
    # permission number of the file )

    check "/etc/passwd permissions are secure (644)"  "[[ \$(stat -c '%a' /etc/passwd) == '644' ]]"
    # Checks /etc/passwd is only writable by root

    check "Automatic security updates installed"      "dpkg -l | grep -q unattended-upgrades"
    #Verifies that unattended-upgrades(tool for automatic updates) is installed so critical security patches apply automatically.
    #unattended-upgrades is a tool for debian-based systems usd for automatic updates.
    
    echo ""
    echo "Summary: $PASS Passed | $FAIL Failed"

    if [[ "$MODE" == "full" ]]; then
        echo ""
        echo "--- 2. LYNIS DEEP AUDIT RESULTS ---"
        DAT="/var/log/lynis-report.dat"
        echo "Hardening Score : $(grep '^hardening_index=' "$DAT" | cut -d'=' -f2) / 100" #Displays Hardening score to know overall security status of the system
        echo "Tests Executed  : $(grep '^lynis_tests_done=' "$DAT" | cut -d'=' -f2)" #Displays no.of tests executed by Lynis 
        echo ""
        echo "[!] High-Priority Warnings:" #Gives high-priority warnings that need immeadiate attention/hardening action
        grep '^warning\[\]=' "$DAT" | cut -d'=' -f2 | awk -F'|' '{print "  - [" $1 "] " $2}' || echo "  None"
        echo ""
        echo "[+] Top 10 Hardening Suggestions:"
        grep '^suggestion\[\]=' "$DAT" | cut -d'=' -f2 | awk -F'|' '{print "  - [" $1 "] " $2}' | head -n 10
    fi
    echo "===================================================="
} | tee "$REPORT"

echo -e "\n[*] Saved to: $REPORT"



