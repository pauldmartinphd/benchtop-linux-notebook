#!/bin/bash
# Read-only follow-up checks on the second VM installation.
# Run with: sudo bash vm2-check2.sh
sec() { printf '\n===== %s =====\n' "$1"; }
U=${SUDO_USER:-tester}

sec "sshd: when it was enabled"
ls -l --time-style=long-iso /etc/systemd/system/multi-user.target.wants/sshd.service 2>&1
journalctl -q --no-pager -o short-iso -u sshd | grep -E 'Starting|Started' | head -6 | cut -c1-160

sec "polkit: who counts as administrator"
ls -l /etc/polkit-1/rules.d /usr/share/polkit-1/rules.d 2>&1
grep -rs -A4 addAdminRule /etc/polkit-1/rules.d /usr/share/polkit-1/rules.d | cut -c1-200
id "$U"
echo "--- polkit lines of this boot"
journalctl -b -q --no-pager | grep -i polkit | grep -v -i -E 'registered authentication agent|unregistered authentication agent' | tail -12 | cut -c1-260

sec "session start: what failed"
journalctl -b -q --no-pager -p err -o json | grep -o -E '"(USER_UNIT|UNIT)":"[^"]*"' | sort | uniq -c
journalctl -b -q --no-pager | grep -B4 'Failed to start Application launched' | cut -c1-240 | head -40

sec "hwclock: what starts it"
rpm -q qemu-guest-agent spice-vdagent
systemctl is-active qemu-guest-agent 2>&1
ls -lZ /etc/adjtime 2>&1
grep 'comm="hwclock"' /var/log/audit/audit.log | sed -E 's/.*audit\(([0-9]+)\.[0-9]+:[0-9]+\).*pid=([0-9]+) .*/\1 \2/' | while read -r t p; do
    printf '%s pid %s\n' "$(date -d "@$t" '+%F %T')" "$p"
done
journalctl -b -q --no-pager | grep -i -E 'hwclock|guest-set-time|qemu-ga|adjtime' | head -12 | cut -c1-220
grep -rls hwclock /usr/lib/systemd/system /etc/systemd/system /usr/lib/udev/rules.d /usr/lib/NetworkManager 2>/dev/null | head

sec "console greeting"
grep -rs . /etc/issue /usr/lib/issue.d /etc/issue.d /run/issue.d 2>/dev/null | cut -c1-200 | head -12
rpm -qf /usr/lib/issue.d/* 2>/dev/null | sort -u

sec "SELinux labels"
out=$(restorecon -Rnv / 2>/dev/null | grep -v -E ' /(run|dev|proc|sys)/')
printf 'all: %s\n' "$(printf '%s\n' "$out" | grep -c .)"
printf 'under /var/cache/zypp: %s\n' "$(printf '%s\n' "$out" | grep -c ' /var/cache/zypp/')"
printf '%s\n' "$out" | grep -v ' /var/cache/zypp/' | head -20 | cut -c1-200
printf 'denials that name unlabeled_t: %s\n' "$(grep 'avc:  denied' /var/log/audit/audit.log | grep -c unlabeled_t)"

sec "GeoClue"
journalctl -q --no-pager -u geoclue | tail -8 | cut -c1-220
