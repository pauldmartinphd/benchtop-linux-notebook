#!/bin/bash
# Test on the throwaway TCBL VM only: add "discard" to the options of every
# /etc/crypttab entry and regenerate the initrd with sdbootutil, which also
# updates the TPM predictions. Changes /etc/crypttab and the boot entries.
# Run as root:  sudo bash vm-discard-test.sh   and then restart the VM.
exec 2>&1
export SYSTEMD_COLORS=0 NO_COLOR=1
cp -a /etc/crypttab /etc/crypttab.before-discard-test
awk '/^[[:space:]]*(#|$)/ { print; next }
     NF >= 4 && $4 !~ /(^|,)discard(,|$)/ { $4 = $4 ",discard" }
     NF == 3 { $4 = "discard" }
     { print }' /etc/crypttab.before-discard-test > /etc/crypttab
echo "--- /etc/crypttab now"; cat /etc/crypttab
echo "--- sdbootutil mkinitrd"
sdbootutil mkinitrd; echo "exit status: $?"
echo "--- sdbootutil status"
sdbootutil status
