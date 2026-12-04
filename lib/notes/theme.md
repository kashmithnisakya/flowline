# theme

Theme preference: light, dark, or follow the system. Applied by toggling the
`dark` class on <html>, persisted in localStorage; the layout applies it on
mount and the account menu, the palette and Preferences change it.

## THEME_KEY

The page ground per theme, for the browser's own chrome on phones.

## THEME_CHOICES

Paint the theme at module-import time, before React mounts anything;
the layout re-applies it on mount for good measure.
The theme picker's choices: [value, label].

## applyTheme

Every change ends in a `flowline:theme` window event, so the chrome's theme
controls stay in step when the palette or Preferences flips it.

The ground behind a short page is the <html> background, so a theme
change has to move it and the colour scheme with the class.

## isDarkNow

True when the dark palette is showing right now ("system" resolved).

## watchTheme

Keep a live session honest: on "system" the OS can flip mid-session (a
scheduled sunset switch), and a choice made in another tab should not leave
this one stale. Both handlers re-read the preference at event time, so an
explicit light/dark choice still wins over the OS.
