# Open questions and leads

[Notebook](../README.md) · [References](README.md) · [Design](../System%20Design/System%20Core/Distro%20Vision.md)

I keep leads here until I have enough information to evaluate them in a particular subsystem. I preserved the original list in [Imported notes](Imported%20Notes.md).

## GNOME extensions

I moved the [extensions I want to try](../Personal/Applications%20to%20try.md#other-leads) into my Linux notes. I keep [Benchtop’s extension choices](../System%20Design/UX%20and%20Desktop/GNOME%20Extensions.md) with the GNOME configuration.

## Applications

My [applications to try](../Personal/Applications%20to%20try.md) include Indeks, Mapache, Din and Sidra. The [application list for the distribution](../System%20Design/Applications/Application%20List.md) has a different purpose.

## Hardware families to investigate

The original list named Apple MacBook, Microsoft Surface, ASUS ROG/ProArt, Razer Blade, Lenovo ThinkPad, Dell Precision/Latitude/XPS, HP EliteBook, and HP ZBook. These are evaluation candidates, not a supported-model list. Any selected model must meet the [hardware baseline](../README.md#supported-hardware-baseline); the family name alone does not establish CPU architecture or compatibility.

## Decision on temporary storage

I kept `/tmp` on tmpfs and limited it to 20% of RAM. I moved the rationale and alternatives to [Storage and I/O](../System%20Design/Performance/Storage%20and%20IO.md).
