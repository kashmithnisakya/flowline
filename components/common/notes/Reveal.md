# Reveal

The swap from a page's first-load frame to its content: both sit in one
grid cell for 150ms, the frame fading out under the content fading in, so no
frame in between is blank. Mounted ready (a cached read) it draws the content
plainly; if `ready` drops again with nothing on screen, the frame comes back.
