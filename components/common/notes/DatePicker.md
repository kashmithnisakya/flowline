# DatePicker

A month-grid date picker replacing the native input: the trigger shows the
date the way a person says it, the dropdown is a grid with prev/next controls.
`iconOnly` shrinks the trigger to a calendar button named by `label`.

## daysIn

Days in month, month 0-11.

## firstOffset

Monday-first column index of day 1, month 0-11.

## DatePicker

An empty value (nothing picked yet) anchors the grid to today.

Kept out of the grid slot: a multi-statement handler written inline
there compiles into a push onto the rendered children.
