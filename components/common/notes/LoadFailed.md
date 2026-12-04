# LoadFailed

What a page shows when its data did not arrive. Two volumes: a full panel
for a first load that produced nothing (an empty board must not read as "no
tasks"), and a one-line strip when a later refresh failed but the page still
has data worth keeping on screen.

## StaleDataStrip

`since` is the wall-clock time of the last good load ("10:42"); empty
hides the "showing data from" part.
