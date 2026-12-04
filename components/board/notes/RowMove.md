# RowMove

A row's move control: the arrow button, and the step menu in its place
while open (M on a focused row opens it too). The menu mounts only while
open, so a long board renders one menu at most.

## RowMove

The row may sit in another group after a move, so focus goes back to
it by id rather than through a ref.
