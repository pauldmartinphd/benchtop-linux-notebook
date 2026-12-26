# Security architecture

[Notebook](../../README.md) · [Security](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I want the workstation to receive fixes promptly and expose only the services I intend to use. The following notes distinguish the defaults I selected from changes I tested on one machine and proposals that still depend on upstream work.

The [December installation checks](../../Test%20Results/Agama%20VM/Build16.1.md) cover the firewall, disk unlock and administrative access. My [December 12 review](../../Build%20Log/2026-12-12.md) concerns a different system, silversurfer.

## Principles

I use a rolling base to reduce the delay in receiving updates. I am interested in measuring the interval between an upstream fix and the version that actually reaches the machine. The package version alone can be misleading when maintainers backport a fix.

I keep the base immutable and want to remove dependencies on GTK 2 and Python 2 where the application set permits it. I prefer userspace implementations for legacy filesystems and file sharing protocols.

## Kernel Security

* [KSPP](https://kspp.github.io/) — Kernel Self Protection Project
* [Kicksecure security-misc](https://www.kicksecure.com/wiki/Security-misc) / [GitHub](https://github.com/Kicksecure/security-misc)
* [Clear Linux Security](https://www.clearlinux.org/clear-linux-documentation/guides/clear/security.html)

### Magic SysRq Key

#### /etc/sysctl.d/30-sysrq.conf

	kernel.sysrq = 0

openSUSE defaults to 184, which allows sync, remount read-only, reboot/poweroff and debugging dumps from the keyboard.  I disabled the keyboard shortcuts.  Root can still use /proc/sysrq-trigger
[Link](https://docs.kernel.org/admin-guide/sysrq.html)

## Firewalls

### Inbound

I chose firewalld for its connection zones and NetworkManager integration. I had previously considered ufw. I keep the [zone definitions and tests](../Networking/Network%20Services.md#firewall-configuration) with the network services that depend on them. I used the following commands to inspect the configuration.

    sudo firewall-cmd --state                     # Check if running
    sudo firewall-cmd --get-default-zone          # Show default zone
    sudo firewall-cmd --list-all                  # Show current rules

For a GUI: `firewall-config` (GTK) or Cockpit's firewall panel.

### Outbound

[OpenSnitch](https://github.com/evilsocket/opensnitch) — Application-level outbound firewall (similar to Little Snitch on macOS). Prompts the user when an application tries to make an outbound connection for the first time. The aim is to make unexpected outbound connections visible to the user.

#### Proposed GNOME Settings control

On December 4 I proposed adding a control for OpenSnitch to GNOME Settings. I still need to resolve the following questions.

- Packaging: OpenSnitch is not in openSUSE's Factory under the names opensnitch or opensnitch-ui (checked December 4), so TCBL would build it
- Its own interface is a separate Qt program.  What of it the control in GNOME Settings replaces, and what it only opens
- How GNOME Settings is extended.  It is not known to accept panels from outside its own source; not checked
- How it goes with firewalld, which handles the inbound side ([Network Services](../Networking/Network%20Services.md))
- What the user meets once it is on: a question for each program's first connection

## Rust Replacements for Security-Critical Tools

* https://discourse.ubuntu.com/t/carefully-but-purposefully-oxidising-ubuntu/56995
* https://www.phoronix.com/news/Ubuntu-25.10-sudo-rs-Default
* https://ubuntu.com/blog/tpm-backed-full-disk-encryption-is-coming-to-ubuntu

## Cryptography and Encryption

### Crypto Policies

* [Ubuntu crypto-config](https://github.com/canonical/crypto-config)
* [Fedora crypto-policies](https://gitlab.com/redhat-crypto/fedora-crypto-policies)
* [openSUSE crypto-policies](https://en.opensuse.org/SDB:Crypto-policies)

#### December 12 review of the defaults

I decided to retain openSUSE’s group order and leave host key creation to OpenSSH. I recorded a separate setting for newly generated GnuPG keys. I tried that setting with GnuPG 2.4.4 outside Benchtop. My test of the defaults on silversurfer used a different version, 2.5.24.

#### Initial criteria and observations

I started the December 12 review with the following objectives. The second check led me to revise some of them.

* TCBL's defaults move to post-quantum algorithms as far as they can.
* 256-bit elliptic curves are dropped as defaults.
* 2048-bit RSA is deprecated; where RSA is used, 4096 bits is the default.
* These are strongly preferred defaults, not bans: nothing is removed where removing it would break the use altogether.
* What TCBL accepts from other parties is decided after measuring on a TCBL machine which of the servers it depends on would be refused.
* WireGuard and Tailscale, which use Curve25519 alone, stay for now and are recorded as not post-quantum.

What happened in December 2026, from news reports and analyses; none of the original statements was read here:

* December 2: the NSA told operators of national security systems to speed up the move to post-quantum cryptography.  Its advisory, as reported, asks them to look for elliptic curves other than P-384 and P-521 and for EdDSA, says to use P-384, names RSA of 3,072 bits or P-384 as the base for roots, and asks for hybrid key exchange.  A joint statement of the White House cyber office, the NSA and CISA says the discoveries behind it are not an immediate and widespread threat; eight technology companies issued a statement of their own.
* December 3 and after: Chrome will stop trusting certification authority keys on P-256 on March 15, 2027 (roots and intermediates; a site's own P-256 key is not the trigger).  Firefox and Edge name the same date, Apple forbids authorities to sign with P-256 keys from January 15, 2027, and Windows removes P-256 roots on February 23, 2027.  The browsers keep the hybrid X25519MLKEM768 for key exchange.  One analysis of the certificate logs counts 27.5% of November's certificates as issued by an authority with a P-256 key.
* No break of P-256 has been published.  What is public: Mozilla speaks of a substantial advance in classical cryptanalysis of at least one widely used public-key system, without naming it, and lists P-256, Curve25519 and RSA-2048 as the weaker choices and P-384 and RSA-4096 as not believed to be at immediate risk; a cryptographer infers from the advisory's wording that all 256-bit curves are weaker than thought; a report at second hand says P-256 is broken, without details.  Whether Curve25519 is affected as P-256 is, is not known.
* November 30: papers describe a quantum algorithm for the lattice problems under ML-KEM and ML-DSA that is far from practical.  A reason to keep hybrids, with a strong classical half, and not to use post-quantum algorithms alone.

What follows for TCBL, before any measurement:

* Can be preferred by configuration: the order of TLS key exchange groups and signature algorithms and the smallest RSA size, through crypto-policies, which takes policy modules of a distribution's own; hybrids with P-384 ahead of those with X25519, and both ahead of any classical exchange.  The keys a TCBL machine creates for itself: SSH host keys (measured below), GnuPG's default for new keys, OpenSSL's default size for new RSA keys, and the certificates that Cockpit and CUPS make for themselves.  Which of these has a setting, and which would need a script, is to find out.
* Cannot be changed by TCBL: Secure Boot (the firmware's and openSUSE's RSA-2048 signatures); the TPM, whose storage key under systemd is on P-256 (`tpm2-primary-alg: ecc` in the disk's header); openSUSE's and OBS's package signing (TCBL's own repository key is RSA-4096; signatures with post-quantum keys need RPM 6 and OpenPGP v6, which Fedora proposes for Fedora 48); the certificates of the servers TCBL talks to; WireGuard's and Tailscale's Curve25519; Bluetooth pairing, WPA3 and passkeys, which use P-256 by their specifications; and Flatpak applications, the browser among them, which bring their own libraries and follow their own makers.
* Seen from the Mac on December 12: github.com presents a chain with a P-256 intermediate, so it is among the sites that have to change by March.
* The measurement: `pqc-check.sh` (in `_silversurfer`, reading only), which lists the active policy and its back-ends, what OpenSSL, OpenSSH and GnuTLS offer and prefer, the host and user key types, what is negotiated with the servers TCBL depends on and the keys in their chains, GnuPG's and rpm's keys, the Secure Boot keys, and the disk's and the TPM's algorithms.

Measured on silversurfer, December 12 (Tumbleweed of that week: crypto-policies 20250714, OpenSSL 4.1.0 as the `openssl` command with 3.5.3 beside it, OpenSSH 10.6p2, GnuTLS 3.8.13, NSS 3.133, GnuPG 2.5.24, rpm 4.20.1, strongSwan 6.1.0):

* Already post-quantum first, with nothing set by TCBL: openSUSE's DEFAULT policy puts the hybrids ahead of every classical group for OpenSSL and GnuTLS (X25519MLKEM768, then SecP256r1MLKEM768, then SecP384r1MLKEM1024) and accepts ML-DSA signatures; OpenSSH's key exchange list starts with `sntrup761x25519-sha512` and `mlkem768x25519-sha256`.  Seven of the nine servers tried negotiated X25519MLKEM768: download.opensuse.org, build.opensuse.org, dl.flathub.org, flathub.org, formulae.brew.sh, Tailscale's control server and www.google.com.  github.com and ghcr.io negotiated no post-quantum group (which classical one, the script did not capture).
* The classical order behind the hybrids runs against the new direction: X25519, then P-256, then X448, P-521 and P-384 last; and among signatures P-256 comes first.
* What refusing would break: RSA-2048 is in the chains of both Flathub hosts and of Homebrew's formula site (leaf, and for two of them the intermediate); P-256 is in the chains of github.com and www.google.com (leaf and intermediate) and in the leaf of Tailscale's control server; ghcr.io has a 3,072-bit intermediate.  Only openSUSE's two servers are P-384 throughout.  So refusing 2048-bit RSA or 256-bit curves from others is not workable now, which agrees with the decision to prefer and not to ban.
* SSH host keys as openSUSE creates them: RSA 3072, ECDSA P-256, Ed25519, and the composite ML-DSA-44 with Ed25519.  The post-quantum host key is never offered, and a user's ML-DSA key is not accepted: the policy's lists for `HostKeyAlgorithms` (server) and `PubkeyAcceptedAlgorithms` are older than OpenSSH's `ssh-mldsa44-ed25519` and leave it out.  OpenSSH has no hybrid with P-384; its post-quantum exchanges use X25519, and one unused one uses P-256.  `RequiredRSASize` is 2048.
* libssh's policy lists no post-quantum key exchange at all.
* New RSA keys: `default_bits = 2048`, in `/etc/ssl/openssl.cnf` and again in the policy's OpenSSL back-end.
* `update-crypto-policies` is not installed (crypto-policies-scripts); the back-ends are links to the DEFAULT policy's ready-made files.
* GnuPG has no default set for new keys.  rpm cannot check post-quantum signatures (that needs RPM 6).  The keys rpm trusts are RSA-4096 except one: "SuSE Package Signing Key <build@suse.de>", RSA-2048, from openSUSE's key package; whether anything installed is signed with it is to check.
* Fixed outside TCBL: the firmware's Secure Boot keys (HP's and Microsoft's) and openSUSE's Secure Boot CA are all RSA-2048; the TPM has RSA and ECC with P-256 and P-384 and no post-quantum algorithm; the disk is AES-XTS with a 512-bit key.
* The full output stays on the Mac (`_silversurfer/pqc-check.txt`); I collected it on my own laptop.

#### Options considered after the first check

I considered five changes at this stage.

1. A policy module of TCBL's own on top of DEFAULT that only reorders: the P-384 hybrid first, the X25519 hybrid next (it is what servers offer), the P-256 hybrid last of the three; then P-384, P-521 and X448 ahead of X25519 and P-256; signatures likewise.  Needs crypto-policies-scripts in the base pattern and `update-crypto-policies --set` in the settings package's post-install script.  The module has to be generated and tried before it ships: which groups get a key share, and whether SSH's order follows, depends on the generator.
2. SSH host keys of new installations as RSA 4096 and ECDSA P-384 in place of RSA 3072 and ECDSA P-256.  openSUSE creates only the missing types, so a unit that creates these two first would do it.  Existing machines keep their keys, since a new host key alarms every client that knows the old one.
3. Report to openSUSE that crypto-policies leaves `ssh-mldsa44-ed25519` out, so that the post-quantum host key openSUSE already creates is offered; and that libssh's list has no post-quantum exchange.
4. Check which installed packages the RSA-2048 SUSE key signs; if none, take it out of TCBL's trusted keys.
5. To study before proposing: where the default size of new RSA keys can be set to 4096 without raising the smallest accepted size; what GnuPG 2.5 offers as a post-quantum default for new keys; what Cockpit and CUPS create for themselves.

#### Follow-up on December 12

I initially selected items 1, 2 and 5 for investigation and planned to draft the report for item 3. I recorded the following results that evening.

* 4, checked on silversurfer: every installed package is signed by one of two keys, openSUSE's project key (2,919 packages) and TCBL's OBS key (30), both RSA-4096.  The RSA-2048 SUSE key signs nothing installed.  How it gets into rpm's keys, and whether it can be kept out without a script that undoes openSUSE's key package at every update, is in the second check.
* 1, a draft module (`_silversurfer/tcbl-policy-draft/TCBL.pmod`), generated with upstream crypto-policies at the commit of openSUSE's package and compared with DEFAULT: it reorders and removes nothing; OpenSSL, GnuTLS, NSS, OpenSSH's and libssh's key and signature lists and Libreswan follow; Java, Kerberos and BIND do not change.  One thing has to be measured before the order is fixed: OpenSSL sends a key share only for the first group of each kind, so with the P-384 hybrid first, a server that has only X25519MLKEM768 must ask the client to try again, and one that prefers a group it already has a share for would fall back to classical P-384, which would be a step back.  The second check tries four orders against the servers.  The draft is written against upstream's DEFAULT; openSUSE's own differs (its SSH list has sntrup first), so the module is to be redone on openSUSE's file.
* 3: upstream crypto-policies has what openSUSE's package lacks.  Since July 2026 it knows `ssh-mldsa44-ed25519`, and on December 4 it enabled and prioritized it in DEFAULT; since January 2026 its libssh list has the post-quantum exchanges.  openSUSE's package is 39 commits behind (July 14, 2025).  A lagging package, in other words; it catches up without a report (December 12).
* 2 and 5 wait for the second check (`pqc-check2.sh`, reading only): how openSUSE creates the host keys and in which order sshd reads its configuration; the size OpenSSL gives a new RSA key and how its configuration is built; what GnuPG makes by default and as `pqc`; openSUSE's own DEFAULT, NEXT and CNSA-1.0 policies; where rpm's keys come from; the certificates of Cockpit and CUPS; strongSwan's plugins.

#### Second check on silversurfer

I used snapshot 20261202 and OpenSSL 4.1.0 for this check on December 12. I made the decisions below after examining these results.

* Group order, 12 hosts.  Today's order: X25519MLKEM768 on nine, classical X25519 on the three GitHub hosts that have no hybrid.  P-384 hybrid first: the stronger hybrid on two (download.opensuse.org, Tailscale's control plane); a second round trip and X25519MLKEM768 on three (build and registry.opensuse.org, Google); **classical P-384 with no post-quantum part on four** (both Flathub hosts, formulae.brew.sh, objects.githubusercontent.com), because those servers take a group they already hold a share for.  Shares for both hybrids: every server still chose X25519MLKEM768.  Classical P-384 first: GitHub asks again and takes X25519 all the same.  So the order cannot be improved from the client side; putting P-384 first loses post-quantum protection on a third of the hosts.  openSUSE's order stays.
* With that, a TCBL policy module has nothing left that is worth its delivery (the scripts package and a policy switch at installation).  The gains are upstream's: the ML-DSA host key and libssh's exchanges, which arrive when openSUSE updates its package.  No report.
* Host keys: `sshd.service` runs `sshd-gen-keys-start`, which runs `ssh-keygen -A` unless `SSHD_AUTO_KEYGEN=no` in `/etc/sysconfig/ssh`.  `ssh-keygen -A` has no setting for sizes and creates only the keys that are missing.  RSA 4096 and P-384 therefore need a unit of TCBL's that creates those two before sshd starts.
* The RSA-2048 SUSE key (`39db7c82`, expires October 2, 2028) comes from `openSUSE-build-key`, with four others.  Keeping it out means a patched link of that package.
* New RSA keys: `openssl req` takes 2048 from `[ req ] default_bits` in `/etc/ssl/openssl.cnf`, `openssl genrsa` from the program itself.  The configuration includes other files only for the crypto policy, so the size can be changed only by replacing openSUSE's file.
* GnuPG 2.5.24: a new key is ed25519 with cv25519; as `pqc`, brainpoolP384r1 with a Kyber-768 and brainpoolP256 subkey.  `/etc/gnupg` has no `gpg.conf`.
* Cockpit and CUPS have made no certificate (both directories empty; neither has been used over TLS on this machine).  libssh is 0.11.5.

#### Decisions after the second check

I kept openSUSE’s group order and decided against distributing a separate policy module.

Upstream, read December 12 in two news reports (linuxiac.com, gbhackers.com), not in OpenSSH's own repository: a commit of December 3, 2026 makes ECDSA P-384 the key `ssh-keygen` creates when no type is given and raises the ECDSA default from 256 to 384 bits; a second commit puts the ML-DSA-44 and Ed25519 hybrid first in the signature preference.  Neither is in a release.  The reports say nothing about the keys `ssh-keygen -A` creates or about the RSA default of 3072 bits.  For GnuPG no plan to change the default for new keys was found; a question about it on gnupg-users in April 2026 has no answer on the page read.

I decided against adding a host key service on the basis of the reported OpenSSH change. I selected a separate default for new GnuPG keys.  `etc/gnupg/gpg.conf` in the settings package: `default-new-key-algo rsa4096/cert,sign+rsa4096/encr`.  Tried with GnuPG 2.4.4 outside TCBL: the system-wide file is read and gives an RSA 4096 key with an RSA 4096 encryption subkey; `rsa4096` alone gives a key with no encryption subkey.  Not yet tried with TCBL's GnuPG 2.5.24.

#### Background from November 21

My initial interest was prompted by Rocky Linux 10.3 (November 2026), which added ML-KEM key exchange to IKEv2 (libreswan), hybrid ML-KEM key exchange in SSH's FIPS mode, post-quantum OpenPGP verification, and a NO-HMAC-SHA1 crypto-policies subpolicy ([9to5Linux](https://9to5linux.com/rocky-linux-10-3-released-with-more-post-quantum-cryptography-improvements)).

* In Tumbleweed (checked November 21, 2026): crypto-policies and crypto-policies-scripts 20250714, OpenSSL 3.5.3, OpenSSH 10.6p2, GnuTLS 3.8.13, NSS 3.132, and liboqs 0.16.0 with oqs-provider 0.11.0 (the Open Quantum Safe OpenSSL provider).  TCBL changes none of their defaults.
* To verify on silversurfer, not assumed: which policy is active (`update-crypto-policies --show`); whether OpenSSH negotiates `mlkem768x25519-sha256` by default (`ssh -Q kex`, `ssh -v`); which TLS groups OpenSSL 3.5 offers by default (`openssl list -tls-groups`); and whether GnuTLS and NSS offer hybrid ML-KEM.
* Questions: whether TCBL sets a policy of its own or a subpolicy (for example disabling SHA-1), and how that interacts with openSUSE's packages; whether oqs-provider belongs in a pattern; Flatpak applications (Firefox included) bring their own TLS libraries and ignore the host's policy; and the disk encryption, Secure Boot and TPM chain, which uses no post-quantum algorithms.
* Central management (November 21): one place for algorithms and one for certificates, across the different crypto libraries, as the enterprise distributions do it.  Tumbleweed already has the RHEL pieces.  Algorithms: crypto-policies, whose DEFAULT policy in Tumbleweed generates settings for OpenSSL (and its FIPS mode), GnuTLS, NSS, OpenSSH (client and server), libssh, Kerberos, Java and BIND.  Trust: p11-kit's trust module and `update-ca-certificates` over `/etc/pki/trust/anchors`, read by OpenSSL, GnuTLS and, with `p11-kit-nss-trust`, NSS.  Keys on tokens: p11-kit's PKCS#11 module registry (smart cards through OpenSC, the TPM through `tpm2-pkcs11`).  Certificate enrollment and renewal: certmonger, and sssd for identity; both are in Tumbleweed, FreeIPA's client is not.  Gaps to look at: no GNOME interface for any of it; Flatpak applications, which get the host's trust only through p11-kit's server and ignore crypto-policies; Firefox's own NSS store; programs with bundled roots (Python's certifi, Node.js, Rust's webpki-roots).  Versions checked in Tumbleweed November 21: crypto-policies 20250714, p11-kit 0.26.5, ca-certificates 2+git20260727, certmonger 0.79.20, sssd 2.13.1, tpm2-pkcs11 1.10.1.

### Ideas

* fTPM Integration
* YubiKey Integration
* NitroKey Integration

### Disk Encryption

I describe the [password and TPM configuration I observed](Disk%20unlock.md) separately. The list below includes other capabilities I considered.

* LUKS Volume Encryption
* Cryptomator Cloud Encryption (encrypts individual files/folders for cloud storage — zero-knowledge encryption)
* CryptSetup Opal (hardware-based self-encrypting drive support via TCG Opal 2.0)

### systemd-cryptenroll

These are earlier administrative examples. I used the Agama and sdbootutil records to determine what the installer enrolled on the test machines.

systemd-cryptenroll manages LUKS2 volume key enrollment. It supports:

* **TPM2 binding** — Automatically unlock LUKS volumes when TPM PCR values match (measured boot), without a passphrase
* **FIDO2 tokens** — Unlock with a YubiKey or other FIDO2 security key
* **PKCS#11 tokens** — Unlock with smart cards or hardware security modules
* **Recovery keys** — Generate and enroll a human-readable recovery key as a fallback

Usage examples:

    # Enroll TPM2 (auto-unlock when PCRs match):
    sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7+11 /dev/sdXn

    # Enroll a FIDO2 key:
    sudo systemd-cryptenroll --fido2-device=auto /dev/sdXn

    # Generate a recovery key:
    sudo systemd-cryptenroll --recovery-key /dev/sdXn

    # List enrolled keys:
    sudo systemd-cryptenroll /dev/sdXn

PCR selection determines which measurements are checked. PCR 7 records Secure Boot policy; it does not by itself prove that every part of the boot chain is unchanged. The example also selects PCR 11, used by systemd-stub for the unified kernel image and boot-phase measurements. See the [systemd-cryptenroll reference](https://github.com/systemd/systemd/blob/main/man/systemd-cryptenroll.xml) and the recorded TPM issues below.

### TPM Issues

#### Tailscale

* https://news.ycombinator.com/item?id=46531925
* https://github.com/tailscale/tailscale/issues/17654
* https://github.com/tailscale/tailscale/issues/18288
* https://github.com/tailscale/tailscale/issues/18302

#### Aeon

* https://www.reddit.com/r/AeonDesktop/comments/1pwuvnw/pcr15_validation_again_unable_to_reenroll_please/
* https://www.reddit.com/r/AeonDesktop/comments/1o9wip0/the_validation_of_pcr_15_failed/

## polkit Configuration

The intended administrative model is wheel-based access using the invoking user’s credentials. Polkit authorization and sudo authentication are separate controls. The broad rule below is retained from the notes; its action coverage needs review before treating it as the final policy.

### /polkit-1/rules.d/50-wheel-auth-self.rules

	/* /usr/share/polkit-1/rules.d/50-wheel-auth-self.rules */
	polkit.addRule(function(action, subject) {
	    if (subject.isInGroup("wheel")) {
	        return polkit.Result.AUTH_SELF;
	    }
	});

## Packet Capture for Administrators

Administrators (wheel) capture network traffic with Wireshark without root.  openSUSE's permissions profiles let only the wireshark group run dumpcap, and that group has no members unless someone is added to it

### /usr/share/permissions/packages.d/tc-benchtop-settings.easy (and .secure)

	:package: wireshark
	/usr/bin/dumpcap                                        root:wheel        0750
	 +capabilities cap_net_raw,cap_net_admin=ep

The paranoid profile keeps openSUSE's setting.  An entry in /etc/permissions.local still overrides this

Note: permctl reads the .easy and .secure variants only when a base file named after the package (tc-benchtop-settings) exists, even an empty one

## Change to sudo Authentication (from targetpw)

On the [second Agama installation](../../Test%20Results/Agama%20VM/Build16.1.md#follow-up-checks) I checked that the base pattern supplied `sudo-policy-wheel-auth-self`. Agama had already locked the root account. I retain the earlier manual procedure below to document the original configuration.

openSUSE defaults to `Defaults targetpw` in sudoers, which means `sudo` asks for the **target user's** (root's) password rather than the invoking user's password. The intended Benchtop behavior is to authenticate the invoking administrator instead.

### Earlier sudoers example

    sudo visudo

Change:

    Defaults targetpw

To:

    # Defaults targetpw   (commented out)

And ensure the wheel group has sudo access:

    %wheel ALL=(ALL) ALL

### Root account in the earlier procedure

After confirming sudo works with the user's own password:

    sudo passwd -l root

This locks root’s password while retaining wheel-based sudo access. Other login mechanisms, such as SSH keys, are separate configuration decisions.
