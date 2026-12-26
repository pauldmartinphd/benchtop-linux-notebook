# Benchmark plan

[Notebook](../../README.md) · [Performance](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I want to measure the delay a user experiences while the workstation is busy and the time it takes the background work to finish. I would change one setting at a time and repeat the same interaction on the same hardware. These are proposed tests. I keep [observations of application stalls](Application%20Responsiveness.md) separate from the measurements I plan to collect.

## Latency (Desktop Responsiveness)

I would start with the desktop idle, then repeat the test under each load separately.

* Large file copies (e.g., 50GB dd or rsync between disks)
* Video encoding script (e.g., ffmpeg x265 encoding, all cores)
* All-core compile (e.g., Linux kernel `make -j$(nproc)`)
* Heavy memory pressure (e.g., stress-ng --vm 4 --vm-bytes 80%)
* Concurrent disk + CPU + memory stress

### Measurements

| Measurement | Method and limitation |
|---|---|
| Frame time | `libframetime` or MangoHUD in a Vulkan or OpenGL application. I would also examine the GNOME frame clock with `MUTTER_DEBUG=1`. |
| Input to display | At 240 frames/s each video frame spans about 4.17 ms. I would count from the physical input to the first visible change. `evhz` and `wev` identify input events but omit the delay before display. |
| Scheduling delay | `cyclictest` from rt-tests. I would record the median, 95th and 99th percentiles and maximum. |
| GPU activity | `intel_gpu_top` or `nvtop` alongside frame timing. Utilization alone cannot tell me how many frames I missed. |

For each run I would open and close applications, switch and drag windows, scroll a page and play video. My proposed target under full CPU load is a 99th percentile scheduling delay below 1 ms with no visible stutter during window management. The camera measurement has too little resolution to test a 1 ms scheduling target. It answers a separate question about the entire path from input to display.

## Throughput

I would repeat the following throughput measurements to determine what each latency improvement costs.

### Workloads

* Kernel compile time: `time make -j$(nproc)` on a consistent kernel tree
* File I/O: `fio` with typical desktop patterns (4K random read/write, sequential read/write)
* Network: `iperf3` for TCP/UDP throughput
* Memory bandwidth: `stream` benchmark (STREAM Triad)
* Compression: `zstd` or `lz4` compression/decompression throughput
* General: Phoronix Test Suite (`phoronix-test-suite benchmark pts/build-linux-kernel`)

### Comparison configurations

* Vanilla kernel (same version, default config)
* CachyOS defaults
* Clear Linux defaults
* Fedora Workstation defaults

## Gaming

I would hold the hardware and game versions constant when comparing frame pacing and throughput. I am considering CachyOS and Nobara as comparison systems.

### Frame pacing experiments

* Frame times (not just average FPS — 1% lows and 0.1% lows matter more for perceived smoothness)
* Use MangoHUD to log frame times: `MANGOHUD=1 MANGOHUD_LOG=1 <game>`
* Test with GameMode enabled vs. disabled
* Test with THP always vs. madvise

### Test applications

* A Vulkan-native Linux game (e.g., CS2 on Linux)
* A Proton/Wine game (e.g., Cyberpunk 2077 via Proton)
* An OpenGL game (e.g., Minecraft with shaders)
* A GPU-compute workload (e.g., Blender Cycles render)

### Summary statistics

* Average FPS
* 1% low FPS
* 0.1% low FPS
* Frame time variance (std dev)
* CPU scheduling latency during gameplay (cyclictest in background)

### Instrumentation

* MangoHUD (overlay + logging)
* vkbasalt (post-processing, for visual quality testing)
* Phoronix Test Suite gaming benchmarks
* `gamemode -s` to verify GameMode is active
