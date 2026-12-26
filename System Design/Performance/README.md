# Performance

[Notebook](../../README.md) · [System design](../README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I want the desktop to remain responsive while I compile a large project, copy files or run a computation that uses most of the available memory. A change in scheduling can shorten the delay I notice while switching windows and increase the time it takes to finish the build. I need both measurements to decide whether to keep the change.

## Workloads and measurements

The [application responsiveness investigation](Application%20Responsiveness.md) distinguishes a stalled application from a stalled desktop. My [benchmark plan](Benchmarking.md) covers frame times, input latency, scheduling delay and throughput. The proposed latency threshold is a target. I have yet to establish how often the system meets it.

## Configuration by subsystem

| Setting | What I want to evaluate |
|---|---|
| [Kernel scheduling](Kernel%20Tuning.md) | Preemption, interrupts and the cost of changes to the [kernel build](../Kernel/README.md) |
| [Memory](Memory%20Management.md) | Paging to zram, transparent huge pages, resource limits and behavior under pressure |
| [Storage and I/O](Storage%20and%20IO.md) | Device scheduler selection, removable media, writeback, discard and the size of `/tmp` |
| [Network](Network%20Tuning.md) | The selected CUBIC and fq_codel settings and alternatives for slower links |
| [Power profiles](../System%20Core/Power%20Management.md) | Changes a profile can make to the same parameters I am measuring |
| [Audio](../System%20Core/Audio.md) | Realtime scheduling and memory locking for audio clients |
| [Gaming](Gaming%20Mode.md) | Frame pacing, controller support and changes confined to a game session |

On [November 5](../../Build%20Log/2026-11-05.md) I added System76 Scheduler and Benchtop Focus Priority. I keep that implementation separate from the [additional experiments](Future%20Ideas.md) I am considering. On [November 15](../../Personal/Workstation.md#desktop-settings) I verified that the nice values changed with focus. I have yet to measure the effect on frame times.

For the next comparison I want to repeat the same build with and without focus-based priority changes. I will record how long the build takes and the [delay and frame times](Benchmarking.md#latency-desktop-responsiveness) I observe while switching applications. The [November 15 check](../../Build%20Log/2026-11-15.md) established only that the priorities changed.
