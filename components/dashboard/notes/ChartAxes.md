# ChartAxes

Shared chart parts: the axis top, the y labels, the gridlines and the week
labels. Marks are stretched to the plot and every label is HTML over it, so
text never scales. max() over a list is NaN on the client, hence the loop.

## niceTop

A clean axis top at or above the peak (1.2, 1.5, 2 ... 10 times a power of
ten), whole and even so the midline tick is whole too.

## YAxis

The axis for `values`: its niceTop, the midline and zero.

## XLabels

Every week up to 8 is labelled, then every 2nd or 4th counted back from
the newest; below `sm` only every other printed label shows.
