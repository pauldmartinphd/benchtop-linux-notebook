# Settings and repairs on silversurfer

[Notebook](../README.md) · [My Linux notes](README.md) · [Build log](../Build%20Log/README.md)

I installed this laptop with tik. I kept that installation when I changed the distribution’s installer to Agama, so I check the date and the local overrides before using a result from this machine to describe a fresh installation.

[Thunderbolt dock](Thunderbolt%20dock.md) · [Razer mouse](Razer%20mouse.md) · [Desktop settings](#desktop-settings)

## Missing login screen

I tested a launcher override on November 28 and lost the login screen after rebooting. On [December 3](../Build%20Log/2026-12-03.md) I reached the [rescue shell](../System%20Design/System%20Core/Boot%20and%20Init.md#graphical-logins-only) by tapping Escape during startup. Holding Space did not work. The bare environment variable failed. Passing it through `systemd.setenv=` worked.

I removed my test file `/etc/environment.d/99-tcbl-xdg-test.conf` and the test directory `/etc/tcbl-xdg-test`. GDM started again. The diagnostic in the previous journal was “No GSettings schemas are installed on the system”.

## Screen unlock

On [November 28](../Build%20Log/2026-11-28.md) three missed fingerprints after resume preceded a SIGTRAP in the GDM session worker. I counted 201 failed gdm-password conversations in one second. The session ended. This was a separate event from the launcher test. See [GNOME login and unlock](../System%20Design/UX%20and%20Desktop/GNOME%20Configuration.md#session-loss-after-resume).

## Power and disk unlock

* On [November 15](../Build%20Log/2026-11-15.md) I resumed from suspend with the lid open after testing a closed lid at the login screen. Since the TPM unlocked the disk automatically, I could not check the disk prompt with the lid closed on AC or open on battery.
* For a freeze after logout, check the [dock and lid sequence](Thunderbolt%20dock.md#logout-with-the-lid-closed).
* On [December 19](../Build%20Log/2026-12-19.md) I could connect by SSH only after login. I suspected the laptop had suspended with the lid closed. I have no confirmation.

## Local name resolution

After I restored GDM I could connect from magneto by address, but the host name did not resolve. I had my own `public.xml` on this installation. Check the connection’s active zone before comparing it with the [distribution defaults](../System%20Design/Networking/Network%20Services.md#firewall-configuration).

## Desktop settings

| Item | What I checked |
|---|---|
| Browser | Brave was my choice on this laptop. Benchtop supplies [Firefox](../System%20Design/Applications/Browser%20Configuration.md). |
| Audio and fonts | On [November 28](../Build%20Log/2026-11-28.md) `wpctl status` listed Echo-Cancel Source and `fc-list` showed 480 Sarasa faces. |
| Theme | I disabled Benchtop Theme Switcher after [black flashes](../System%20Design/UX%20and%20Desktop/Theming.md#observations-on-silversurfer). I have yet to isolate the cause. |
| Focus priority | On [November 15](../Build%20Log/2026-11-15.md) I saw the focused application at nice 0 and other applications at nice 6. Changing focus exchanged the priorities. |
