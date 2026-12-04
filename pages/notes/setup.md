# setup

flowline - the setup wizard, three steps on one page with no reloads: name the
workspace and first project, add people, choose how work moves. A step saves only
what it owns when it completes; the last one applies the template and opens the
board with the create dialog. Resumes at the first open step.

Implementations for the setup wizard.

## rememberPeopleStep

A skipped step 2 leaves nothing on the server, so this browser remembers per
project that it was answered and a revisit resumes at step 3.

## SetupPage.boot

Resume at the first open step: no name or no project is step 1; a
project with no flow line is step 2, or 3 once people exist or step 2
was answered here; a flow line means setup is done.

## SetupPage.saveWorkspace

The app header shows the name; tell it without a reload.

## SetupPage.addPerson

The question was who works on this project, so put them on it.

## SetupPage.continuePeople

A name still in the fields counts: moving on must not drop it.

## SetupPage.goBack

Everything a step saved stays saved; its fields keep what was typed.

## SetupPage.drawOwn

start=blank asks the flow line page for its empty designer rather than
the template picker; nothing is written here.

## SetupPage.radioKey

Radio group keys: arrows move and select, Enter also opens the board.

## SetupPage.finish

A flow line that already exists comes back unchanged, so a second
click (or a resumed setup) still lands on the same board.
