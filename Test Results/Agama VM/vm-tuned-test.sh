#!/bin/bash
# On the throwaway TCBL VM. Part 1 reads only. Part 2 is a test that changes
# the VM: a tmpfiles.d line for /var/log/tuned in /etc, applied at once.
# Run as root:  sudo bash vm-tuned-test.sh
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1 SYSTEMD_PAGER=cat
sec() { echo; echo "===== $* ====="; }

sec "is /var/log/tuned a ghost entry of the package (g = not created by rpm)"
rpm -q --qf '[%{FILEFLAGS:fflags} %{FILENAMES}\n]' tuned | grep -E 'log/tuned|run/tuned'

sec "labels that differ from the policy, whole system"
restorecon -Rnv / 2>/dev/null > /tmp/relabel.txt
wc -l < /tmp/relabel.txt
sed -E 's/^Would relabel //' /tmp/relabel.txt | cut -c1-200 | head -40

sec "how the installer formatted the disk"
L=/var/log/agama-installation/logs.tar.gz
tar -xzOf $L --wildcards '*/y2log' | grep -a -E 'cryptsetup.*luksFormat' | sed -E 's/(pass(word|phrase)|key-file)[^ ,]*/\1…/gi' | cut -c1-400 | head -4
tar -xzOf $L --wildcards '*/14-committed.yml' | grep -a -n -i -E 'luks|pbkdf|encryption' | head -12
tar -xzOf $L --wildcards '*/journal.out.log' | grep -a -E 'sdbootutil|systemd-cryptenroll|luksAddKey|luksConvertKey|luksChangeKey' | cut -c1-260 | head -20

sec "TEST: a tmpfiles.d line for /var/log/tuned"
printf '%s\n' '# test of a line for tc-benchtop-settings' 'd /var/log/tuned 0755 root root -' > /etc/tmpfiles.d/90-tcbl-tuned-log.conf
systemd-tmpfiles --create /etc/tmpfiles.d/90-tcbl-tuned-log.conf; echo "tmpfiles exit: $?"
ls -ldZ /var/log/tuned
systemctl reset-failed tuned-ppd.service
systemctl start tuned-ppd.service; echo "start exit: $?"
sleep 5
systemctl is-active tuned-ppd.service
ls -lZ /var/log/tuned
busctl call net.hadess.PowerProfiles /net/hadess/PowerProfiles org.freedesktop.DBus.Properties Get ss net.hadess.PowerProfiles ActiveProfile
systemctl is-system-running
