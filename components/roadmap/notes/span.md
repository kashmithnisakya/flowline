# span

Day arithmetic for the roadmap window. Days are read as UTC so DST never
shifts one, and positions are percentages of the window.

## mondayOf

The Monday on or before a day. Day 0 of the epoch was a Thursday, so
(days + 3) % 7 counts days since Monday without a locale.

## spanStyle

Left edge and width of [first, last] (inclusive days) inside a window of
`total` days from day `origin`, clipped to it, never under 24px wide.
