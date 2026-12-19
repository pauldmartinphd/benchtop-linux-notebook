# Boot and Init

## Boot Chain

* OpenBMC
* CoreBoot signed BIOS w/ no ME
* UEFI Secure Boot w/ HW root of Trust
* Automatic Disk Unlock or Passphrase
* Plymouth
    * GRUB Proper Resolution
    * Flicker-free Boot
    * Hide Kernel Messages on Sleep/Wake
    * Suppress All Messages

## Quiet Boot with Plymouth

##### /etc/kernel/cmdline

    quiet loglevel=2 vt.global_cursor_default=0 splash
    sdbootutil update-all-entries

##### /etc/systemd/system.conf.d/10-show-status.conf

    # Show service status messages only when a step fails or boot takes more than 25 seconds
    [Manager]
    ShowStatus=auto

Note: with `auto`, a hang shows up as "A start job is running for ..." once boot has run for 25 seconds; press Esc on the Plymouth splash to see it.  `quiet` on the kernel command line would otherwise select `error`, which shows failures but not a step that hangs, and `no` hides both

## Shutdown Timeout

    mkdir -p /etc/systemd/system.conf.d /etc/systemd/user.conf.d /etc/systemd/system/user@.service.d

##### /etc/systemd/system.conf.d/10-shutdown.conf

    # Change default stop time for processes from 90 seconds to 15 seconds
    [Manager]
    DefaultTimeoutStopSec=15s

##### /etc/systemd/user.conf.d/10-shutdown.conf

    # Change default stop time for user session processes from 90 seconds to 15 seconds
    [Manager]
    DefaultTimeoutStopSec=15s

##### /etc/systemd/system/user@.service.d/10-shutdown.conf

    # Change stop time for the user session from 120 seconds to 15 seconds
    [Service]
    TimeoutStopSec=15s

## Auto-Update with Notify

    echo 'REBOOT_METHOD=notify' | sudo tee /etc/transactional-update.conf
    sudo systemctl enable --now transactional-update.timer
    systemctl --user enable --now transactional-update-notifier.service
    sudo systemctl enable health-checker.service
    sudo systemctl enable create-dirs-from-rpmdb.service

	sudo install -d -m 0755 /etc/rebootmgr/rebootmgr.conf.d
	printf '[rebootmgr]\nstrategy=off\n' | sudo tee /etc/rebootmgr/rebootmgr.conf.d/50-strategy.conf
	sudo systemctl restart rebootmgr
    sudo systemctl disable --now rebootmgr.service

health-checker rolls back if the first boot after an update fails: TCBL's patched version (home:technicomp:benchtop) makes the newest snapshot that passed the checks the default for the next boot, without rebooting or starting an emergency shell.  create-dirs-from-rpmdb creates the /var directories of packages installed by transactional-update

### x86-64-v3 Libraries

After an update, install the x86-64-v3 optimized builds of the system libraries (glibc HWCAPS) on CPUs that support them.  x86-64-v3-libraries.service runs this while the update waits for a restart:

    transactional-update --continue --non-interactive pkg in --force --recommends patterns-glibc-hwcaps-x86_64_v3
[Link](https://build.opensuse.org/package/show/openSUSE:Factory/x86_64_v3-branding-Aeon)

## DBUS Broker

	systemctl enable dbus-broker.service
    sudo systemctl --global enable dbus-broker.service
Note: I believe this is now OpenSUSE default

## systemd-bsod

systemd-bsod (introduced in systemd 255) displays a full-screen error message on the framebuffer when the system fails to boot. It captures the emergency-level log messages and renders them in a readable format, similar to Windows' blue screen. This replaces the old behavior of dropping to a tiny-font emergency shell that most users cannot read.

To enable:

    sudo systemctl enable systemd-bsod.service

Note: Requires the framebuffer to be available at early boot (i.e., working Plymouth/KMS). On OpenSUSE MicroOS/Aeon, this may already be enabled.

## Graphical Logins Only

No text logins on the virtual consoles.  The first console belongs to the login screen

    sudo systemctl disable getty@tty1.service

##### /etc/systemd/logind.conf.d/10-no-text-login.conf

    [Login]
    NAutoVTs=0
    ReserveVT=0

For a rescue shell when the desktop doesn't start: tap Escape repeatedly while the computer starts to show the boot menu, press e, and add `systemd.unit=rescue.target systemd.setenv=SYSTEMD_SULOGIN_FORCE=1` to the kernel command line.  root has no password, and SYSTEMD_SULOGIN_FORCE=1 lets the rescue shell start without one; systemd hands it to the rescue shell only in the systemd.setenv= form.  The TPM only unlocks the disk for the unchanged command line, so the disk asks for its recovery key.  Used on silversurfer on December 3, 2026, with quiet, loglevel=2 and splash also removed from the line

#TODO — Recovery when the login screen does not start (silversurfer, November 28 to December 3, 2026).  After a test file in /etc/environment.d set XDG_DATA_DIRS for every session manager, the laptop came up without a login screen: the screen stayed black, Escape showed the boot messages ending at "Finished Plymouth switch root service", and with quiet, loglevel=2 and splash removed the kernel messages ran to about 21 seconds, with services starting, and nothing followed.  Removing the file from the rescue shell restored the boot, so the file was the cause.  The journal of the failed boots shows the login screen's gnome-session aborting with "No GSettings schemas are installed on the system" six times within two seconds, after which GDM logged "maximum number of display failures reached. Giving up." and put nothing on the screen; the rest of the system was running.  The likely reason, from the sources and not observed on the machine: OpenSUSE builds PAM with libeconf, and with it pam_env reads /etc/environment.d as drop-ins of /etc/environment and takes each value literally, where systemd expands ${VAR:-default}.  The test file used that syntax, so a session started through PAM would get an XDG_DATA_DIRS with no usable directory in it.  systemd 262's own parser expands the line correctly (run on silversurfer, December 3).  Consequence: on OpenSUSE a file in /etc/environment.d must not use systemd's variable syntax.  TCBL's own file (90-tcbl-qt.conf) is in /usr/lib/environment.d, which pam_env does not read, and uses none.  What the repair showed:

- Boot menu: holding Space did not show it; tapping Escape did
- Rescue shell: the instruction as documented until December 3 (a bare SYSTEMD_SULOGIN_FORCE=1) ended in "Cannot open access to console, the root account is locked"; the systemd.setenv= form above worked
- ssh: not tested during the failure; the attempt went to another device's address, which was mistaken for silversurfer's.  After the repair, ssh from magneto works by address and not by name (silversurfer and silversurfer.pauldmartin.net do not resolve), so it would have been a repair path only with the address known
- Not tried: a text login for one boot (systemd.wants=getty@tty2.service), the debug shell (systemd.debug_shell, Ctrl+Alt+F9), the previous snapshot from the boot menu

Open:

- A way to the boot menu that works on every machine
- A message on screen when the login screen fails, in place of a black or frozen screen
- Finding a TCBL machine by name on the local network: see the TODO in [Network Services](../Networking/Network%20Services.md)
- The pam_env explanation confirmed in a VM, and whether upstream knows of it
- The untried repair paths, in a VM
- Tests that change /etc go to a VM first

## The Disk Prompt and Restarts

The laptop restarted on November 2 at 22:08 while suspended and waited at the disk prompt until the next afternoon.  Nothing manages power at the prompt: logind, which suspends on a closed lid, and GNOME start only once the disk is unlocked.

- What happened: the laptop entered suspend (s2idle) at 22:08:26, and the next kernel started at 22:09:56.  The AMD reset reason was "software wrote 0xE to reset control register 0xCF9" during an ACPI power state transition: a reset requested by software, either the kernel after a crash or the firmware.  There was no crash record in pstore.  The automatic update was not the cause: none ran, and `REBOOT_METHOD=notify` was in effect.  The cause is not known yet.  A cause specific to Jan will not be tested (November 15); the next tests are ordinary suspends, including with the lid closed at the login screen.
- `kernel.panic` was 5, so the kernel restarts 5 seconds after a crash.  openSUSE's kernel default (`CONFIG_PANIC_TIMEOUT`) is 90; health-checker's `/usr/lib/sysctl.d/health-checker.conf` sets 5, so that a boot that crashes restarts and health-checker can roll back (found November 15).  On September 24, `panic=0` was tried and dropped ("rely on upstream's restart after a kernel panic"), and tcbl-panic-restart.service, which set 5 seconds, was dropped the same day.  The kernel's panic code can only restart or hang; it has no power-off.
- The disk did not unlock because PCR 7 no longer matched the TPM policy (it measures the Secure Boot keys, dbx, shim's SBAT level and the MOK list).  The boot of 21:33 that evening already needed the key, so the change came before the reset.  sdbootutil's prediction update then failed, because no recovery PIN was reachable.  The repair is in the recovery-key TODO in [Build Configuration](../Build%20Configuration.md).
- At the login screen, after a restart that unlocks: logind suspends a laptop with a closed lid once its 30-second startup grace period ends, unless an external monitor or a dock is connected; with the lid open, GNOME suspends after 15 minutes idle (gnome-settings-daemon's defaults; openSUSE changes them only for SLE and Leap).  The closed lid was tested on November 15: logind suspended 17 seconds after the lid closed, and the laptop resumed when it opened.
- #TODO — Track upstream.  The login screen should follow the user's settings (GNOME Settings issue #2185: with one user, copy that user's settings to the login screen; with several, choose whose).  The lid at the login screen is logind's system-wide rule, which that design does not cover.  No TCBL copy (Paul, December 19).
- Power-off at the disk prompt (November 5, tc-benchtop-settings, dracut module `95disk-prompt-lid-poweroff`): in the initrd, once the lid has been closed on battery for 3 minutes without a break, the computer powers off.  With the lid open, on AC power, or without a lid switch, it waits.  The first design, a 5-minute limit in every case, was dropped.  The module adds the lid and AC drivers to the initrd.  Tested with simulated lid and power states and in a test initrd, not yet in a real boot.
- kdump, to record what crashes in suspend: decided against, November 5.

## Console renderer idea (kmscon)

Consider replacing the kernel's fbcon with [kmscon](https://github.com/kmscon/kmscon), a userspace KMS/DRM console that renders a scalable font (the TTF monospace stack rather than fbcon's bitmap font), with Unicode, scrollback and a mouse.  The maintained revival is at version 10, packaged in openSUSE:Factory with the freetype renderer and libseat, so it needs no new packaging.  [Fedora write-up](https://fedoramagazine.org/modernizing-the-console-with-kmscon/)

This records an idea, not a decision.  kmscon renders the virtual terminals, and Graphical Logins Only turns those off (NAutoVTs=0, getty disabled, tty1 is the login screen).  kmscon is a late systemd service, so it does not render the early-boot kernel messages or the rescue sulogin shell, which stay on fbcon.  Using it would mean reopening text consoles as kmscon VTs, which reverses the graphical-only choice for those terminals.

Open questions before any switch: whether to stay graphical-only (then kmscon has little to render) or deliberately bring back Ctrl+Alt+F terminals as kmscon consoles; the SELinux gap the openSUSE maintainer flagged (kmscon's issue display is patched out pending policy, so kmscon under the targeted policy needs checking for denials); and the DRM-master handoff between a kmscon VT and GDM on real hardware.  If the real want is only a legible rescue console on a HiDPI panel, a larger console font may do instead.

## Linux Resume Quirks

* Reset Bluetooth
* Reset WiFi
* Reset Trackpad
* Reset Touchscreen

## Flicker-free Boot

A flicker-free boot requires the entire chain from firmware to desktop to maintain the same display mode without any mode-setting transitions:

1. Firmware (UEFI GOP) sets the native resolution
2. GRUB/systemd-boot must not change the video mode — use `GRUB_GFXMODE=auto` or systemd-boot with `console-mode auto`
3. Kernel must use early KMS (Kernel Mode Setting) — the GPU driver must be built into the initramfs, not loaded as a module later
4. Plymouth must use the DRM (direct rendering) backend, not the fbdev fallback

##### /etc/kernel/cmdline (already set in Quiet Boot section)

    quiet loglevel=2 vt.global_cursor_default=0 splash

`vt.global_cursor_default=0` hides the console cursor, which otherwise blinks on screen until Plymouth starts

##### /etc/dracut.conf.d/10-early-kms.conf

    # Force GPU driver into initramfs for early KMS
    # For Intel:
    force_drivers+=" i915 "
    # For AMD:
    force_drivers+=" amdgpu "
    # For NVIDIA (open kernel module):
    force_drivers+=" nvidia nvidia_modeset nvidia_uvm nvidia_drm "

Rebuild initramfs after changes:

    sudo dracut --force

#TODO — The splash ends when the system switches from the initrd (silversurfer, December 3, 2026).  The screen is black from then until the login screen draws, at least 10 seconds by Paul's count.  Plymouth's debug log (one boot with `plymouth.debug`) shows a quit request without retain-splash at the switch, after which Plymouth hides the splash and exits.  The sender is sdbootutil's measure-pcr-validator.service in Tumbleweed's version (1+git20261111.77a75dc): its `ExecStopPost` runs `plymouth quit` whenever the unit stops, and the initrd's cleanup stops it on every boot.  Matched by the timing and by "Stopping Validate LUKS2 devices" on screen just before; Plymouth could not name the sender, which had already exited.  Upstream removed the validator on November 11 (sdbootutil `15e9e9d`: PCR 15 is validated by the TPM2 policy itself), just after Tumbleweed's version.  Decided (Paul, December 3): wait for Tumbleweed's update; no override in TCBL and no sdbootutil of its own.  When Tumbleweed has it: check that the splash stays until the login screen, and remove `measure-pcr-validator.ignore=yes` from 90-tcbl.conf.  The same update ends the doubled kernel options (sdbootutil `5bc6b12`)

- Also in that log: Plymouth draws nothing before amdgpu is up (1.3 to 4.8 seconds).  It waits for the graphics driver and does not use the firmware's framebuffer (efidrm), whose udev event reaches it only together with its removal.  What the screen shows in that time is not checked
- An earlier guess, that Plymouth loses the display when amdgpu replaces efidrm, was wrong: the log shows the splash drawn on amdgpu from 4.8 seconds

## Hide Kernel Messages on Sleep/Wake

Kernel messages during suspend/resume break the visual experience. To suppress them:

##### /etc/kernel/cmdline

    quiet loglevel=0

`loglevel=0` suppresses normal console printing, including KERN_EMERG at level 0: a message is normally printed only when its numeric priority is lower than the console threshold. See the [kernel printk documentation](https://cdn.kernel.org/doc/html/latest/core-api/printk-basics.html). Use `loglevel=2` during development and `loglevel=0` for the final distro image. Alternatively, keep `loglevel=2` and rely on Plymouth to mask the console output visually during suspend/resume transitions.
