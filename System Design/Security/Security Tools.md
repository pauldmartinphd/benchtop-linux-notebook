# Analysis tools

[Notebook](../../README.md) · [Security](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I group the tools I am considering by the work I would do with them. Some require separate packaging decisions. For example, the [OBS link for nmap](../Build%20and%20Packaging/README.md#build-service-project-structure) omits Zenmap. I record [capture privileges](Security%20Architecture.md#packet-capture-for-administrators) separately from the choice of packet analyzer.

## Reverse Engineering and Analysis

* Ghidra — Disassembler/Decompiler
* imHex — Hex editor
* [Seer](https://github.com/epasveer/seer) — GDB GUI
* VSCode
* GDB

## Network Analysis

* Wireshark / termshark (TUI)
* Mitmproxy — MITM proxying
* Zenmap / Nmap — Network scanning

## Forensics

* Sleuthkit — Disk forensics
* Autopsy — Forensic browser
* Volatility — Memory dump analyzer w/ entropy scanner

## Misc

* Cyberchef — Data transformation/encoding
* [devtui](https://github.com/skatkov/devtui) — Developer TUI
* Hashcat (https://hashcat.net/) — GPU-accelerated password auditing; candidate for the role originally listed as L0phtcrack
* John the Ripper (https://www.openwall.com/john/) — Password auditing
* KVM/QEMU — Virtualization for analysis
* Fail2ban — Intrusion prevention

## Capabilities still to cover

* Exploit Scanning
* Web Security Scanning
* MITM Proxying
* Memory Dump Analyzer w/ Entropy Scanner
* Disk Forensics Tools
* OS Hash-check Installs
