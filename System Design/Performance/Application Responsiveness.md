# Application responsiveness

[Notebook](../../README.md) · [Performance](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

On December 9 I recorded an observation that I want to quantify. I encounter applications that stop drawing their windows more frequently on Linux than on macOS. I do not yet have comparative measurements. In particular, a window that stops repainting while I can still move the pointer and switch to another application presents a different problem from a desktop that stops responding altogether.

## Where a stall occurs

An application can block its own event loop while it reads a file or waits for a service. Giving that process more CPU time may have little effect if it is waiting for a reply. On the other hand, several unrelated windows can stall together if a GNOME Shell extension blocks the compositor’s main thread. I need to check both extensions I distribute, Benchtop Focus Priority and Benchtop Theme Switcher.

Mutter checks whether a window is responding and can offer “Wait” or “Force Quit”. I identified `org.gnome.mutter check-alive-timeout` but still need to check the default. I would like to collect the application’s stack when the stall occurs. I am considering Sysprof and the compositor’s check as starting points.

## What I can change in the distribution

I want the other applications to remain usable during a stall, to limit delays introduced by the system and to retain enough evidence to report an application problem upstream. I already use System76 Scheduler to favor the focused application, [threaded interrupts and full preemption](Kernel%20Tuning.md) and [zram](Memory%20Management.md). I have proposed a warning before the system runs out of memory.

I would first check for slow local or network storage, gvfs mounts, synchronous D-Bus calls, name resolution, memory pressure and shader compilation. These are possible causes. I have yet to attribute a particular stall to any of them. My [benchmark plan](Benchmarking.md) separates scheduling delay, frame timing and the delay between an input and a visible response.

## Toolkit behavior to verify

My initial explanation for the difference I noticed on macOS concerns Core Animation’s separate rendering process, off-thread scrolling, priority queues in Grand Central Dispatch and the way the system records a hang. I also want to compare GTK’s main-thread drawing with Qt Quick’s render thread and Qt Widgets. I have yet to check these assumptions against the current toolkits or determine which changes are under consideration upstream. A stack trace at the time of a stall would help establish which comparison is pertinent.
