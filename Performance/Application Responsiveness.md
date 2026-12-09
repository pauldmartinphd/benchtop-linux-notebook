# Application Responsiveness

Requirement (Paul, December 9, 2026): on Linux, applications block the thread that also draws their window more often than on macOS, and the window stops responding. Benchtop needs a way to keep that from happening.

#TODO — Keep applications from becoming unresponsive

- Status: a requirement and a first analysis. Nothing is measured and nothing is decided. The comparison with macOS is an observation, without figures.
- What a distribution cannot do: stop an application's own code from doing slow work on its main thread. That is in each application and its toolkit. "Never" is therefore reachable only in parts:
  1. The desktop stays responsive when an application does not: the pointer, switching windows, the other applications.
  2. The system does not cause the stall: storage, memory, competition for the processor, slow services that the application waits for.
  3. A stalled application is noticed, shown to the user and recorded, so that it can be reported and fixed upstream.
- Why macOS is better placed. From general knowledge, not checked against current sources: animations and scrolling are carried out by a separate render server (Core Animation), and scrolling can continue off the main thread, so a busy main thread shows less; Apple's frameworks move work to queues with priorities (Grand Central Dispatch) and offer asynchronous calls first; the system marks an application as not responding after a few seconds and records the hang. To my knowledge GTK draws on the application's main thread, and Qt Quick has a render thread where Qt Widgets do not; to verify for the current versions.
- Part 1 in GNOME: the compositor is a process of its own, so a stalled application does not stop the pointer or the other windows. mutter asks windows whether they are alive and offers "Force Quit" or "Wait" after `org.gnome.mutter check-alive-timeout` (the key exists; its default is to check). The weaker point is GNOME Shell: the shell and its extensions share the compositor's main thread, so one slow extension stalls the whole desktop. Benchtop ships two extensions of its own, Benchtop Focus Priority and the theme switcher, which must therefore never block.
- Part 2, what Benchtop already has: system76-scheduler with Benchtop Focus Priority, which raises the focused application's priority; threaded interrupts and openSUSE's full preemption ([Kernel Tuning](Kernel%20Tuning.md)); zram and the memory settings ([Memory Management](Memory%20Management.md)); the planned low-memory window.
- To find out:
  - The frequent causes in practice. Candidates, not confirmed: file access on the main thread to slow or network storage and gvfs mounts; synchronous D-Bus calls to services that are slow or just starting; name lookups; memory pressure; shader compilation.
  - A way to record a stall with the application's stack at that moment, as macOS does with spindump. sysprof and mutter's alive check are the starting points.
  - Which work in the toolkits would move drawing or scrolling off the main thread, and whether any of it is planned upstream.
