# AccountMenu

The account menu: who is signed in, the theme and Sign out. The sidebar
opens it from its account card (`card`), the phone header from an avatar.

## AccountMenu

A trigger's asChild needs one literal child: an `{if}` slot compiles to
an array, which Radix's Slot drops, and the menu never opens.
