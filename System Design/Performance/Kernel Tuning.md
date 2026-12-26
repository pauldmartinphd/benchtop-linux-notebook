# Kernel tuning

[Notebook](../../README.md) · [Performance](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I separate changes I can test on the installed kernel from options that require [a different build](../Kernel/README.md). The settings below incorporate my September 16 corrections. A `+` in the earlier command line examples means to append a parameter. I run `sdbootutil update-all-entries` separately.

Where a sysctl, modprobe or systemd setting suffices I use it in preference to another boot parameter. The [packaged command line](../Bootloader/README.md#how-i-distribute-kernel-options) subsequently changed. In particular I dropped `rcutree.enable_rcu_lazy=1` on [October 30](../Installation/Development.md#moving-system-configuration-into-packages) because the kernel lacked `CONFIG_RCU_LAZY`.

## Preemption

The following parameter records the earlier configuration.

### /etc/kernel/cmdline

    +"preempt=full"

### Full preemption and PREEMPT_RT

I originally specified `preempt=full`. On October 30 I removed the explicit option because the openSUSE kernel already provided full preemption. Testing PREEMPT_RT would require a compatible kernel and drivers. I would measure both scheduling latency and throughput. See the [kernel parameter reference](https://www.kernel.org/doc/html/latest/admin-guide/kernel-parameters.html) and [PREEMPT_RT theory of operation](https://www.kernel.org/doc/html/next/core-api/real-time/theory.html).

The following comment prompted my interest in testing PREEMPT_RT. It records the author’s experience.

> "It should be the default in distributions. Exceptions might be worth evaluating for server-specific kernels, but even then I suspect they would find that the throughput penalty is not large enough to make it worth disabling.

> Without PREEMPT_RT, nevermind forcibly large audio buffers, Linux hiccups are so severe they can even be visible as on-screen stutter.

> PREEMPT_RT makes Linux better than both Windows and MacOS for realtime."

[Forum discussion](https://www.phoronix.com/forums/forum/phoronix/latest-phoronix-articles/1490123-linux-very-close-to-enabling-real-time-preempt_rt-support/page2)
[Link](https://lwn.net/Articles/994322/)

### Enable rtkit

	sudo systemctl enable --now rtkit-daemon.service

rtkit-daemon (RealtimeKit) is a D-Bus system service that allows user processes to acquire realtime scheduling priority without being root. It does this safely by limiting the maximum realtime priority and watchdogging processes to prevent system lockups. Required for PipeWire and other audio/media applications to achieve low-latency scheduling.

## Interrupts

I retained the original example so I could identify the options I found on the [November 15 installation](../../Build%20Log/2026-11-15.md). The lazy RCU setting in this example was subsequently removed from the package.

### /etc/kernel/cmdline

    +="threadirqs"
    +="rcu_nocbs=all"
    +="rcutree.enable_rcu_lazy=1"
     sdbootutil update-all-entries

[Link](https://lwn.net/Articles/931920/)

### Enable IRQ Balancing

	systemctl enable --now irqbalance.service

## Watchdog

### /etc/sysctl.d/30-watchdog.conf

    # Disable the soft lockup detector
	kernel.soft_watchdog = 0

	# Disable NMI watchdog
	-kernel.nmi_watchdog = 0

### /etc/modprobe.d/blacklist.conf

    # Blacklist the Intel TCO Watchdog
	blacklist iTCO_wdt

	# Blacklist the AMD SP5100 TCO Watchdog
	blacklist sp5100_tco

	# Blacklist the ACPI/WDAT Watchdog/Timer module
	blacklist wdat_wdt

I considered disabling these watchdogs to reduce boot time and power consumption. I have no timings or power measurements establishing a benefit. The following CachyOS settings were my references.
[Link](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/modprobe.d/blacklist.conf)
[Link](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/sysctl.d/70-cachyos-settings.conf)

Note: the `-` in front of kernel.nmi_watchdog tells systemd-sysctl to ignore the error on machines without an NMI watchdog (some VMs)

## Split Lock Mitigate

### /etc/sysctl.d/30-splitlock.conf

    kernel.split_lock_mitigate = 0

I selected this setting after reading reports of slowdowns in games and other applications. I would need a comparison on Benchtop to quantify any gain.
[Link](https://www.phoronix.com/news/Linux-Splitlock-Hurts-Gaming)
[Link](https://github.com/doitsujin/dxvk/issues/2938)


## Udev Rules for Game Controllers

Extra udev rules for game controllers and other devices included out of the box.
https://github.com/ublue-os/packages/tree/main/packages/ublue-os-udev-rules/src/udev-rules.d

## Tick Rate

`CONFIG_HZ=1000` is a proposed compile-time choice for responsiveness. The original rationale also suggested evaluating `NO_HZ_FULL` to limit throughput costs. Compare scheduling latency, desktop frame times, and CPU-intensive throughput before attributing a benefit to either setting; the notes contain no Benchtop measurements establishing one.


## CachyOS Kernel Reference

The following list was collected as a reference for possible experiments, not as a Benchtop patch set or a verified inventory of the current CachyOS kernel:

* Uses the BORE scheduler
* Built with clang and ThinLTO
* Profiled with AutoFDO
* Choose between 3 kernel schedulers and various sched-ext schedulers for improved responsiveness
* AMD P-State Improvements
* Latest BBRv3 by Google
* le9uo for significantly improved responsiveness during high memory load
* Up-to-date NTSYNC patchset (used with compatible wine/proton builds)
* Compatibility with T2 MacOS devices via t2linux patches
* Per-core CPU energy usage reading for AMD
* ACS Override and v4l2loopback (virtual camera device for OBS, etc.)
* VHBA module for emulating CD/DVD-ROM devices
* Latest ZSTD patchset
* Various other patches (optimized compiler flags, cryptographic improvements, memory management tweaks)

Architecture targets:

* x86-64-v3: the source notes cite 5–20% over x86-64; no Benchtop measurement is recorded
* x86-64-v4: Substantial performance gains through AVX512 support (workload-dependent)
* Zen 4/5: x86-64-v4 instruction set plus additional extensions
