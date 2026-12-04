# roadmap

flowline - Roadmap (/roadmap): twelve weeks of one project's work, each
task a bar from its start to its due date, grouped by step in the board's
column order. A bar opens the board's task sheet in place.

Implementations for the Roadmap page.

------------------------------------------------------------------ columns
The board's column rules, so the groups and the sheet's Step select say
what the board shows. Without a flow line the six statuses stand in.

-------------------------------------------------------------- task dialog

## WEEKS

The window opens two weeks before this one, and moves four at a time.

## RoadmapPage

The workspace read has landed, so the line bar names the real steps.

Only the newest fetch may paint: window and project changes race.

The sidebar (or the title's menu) moved every page to another project.

The empty state names why these weeks are blank and the one fix.

## RoadmapPage.loadShared

One read for the projects, roster, flow line and roles, fired beside
RoadmapSnapshot. A picked project that is gone or archived falls back
to the default one; with no project at all there is nothing to load.

## RoadmapPage.stepGroups

The rows in one group per column, in column order, empty ones left out.

## RoadmapPage.closeTask

Closing hands focus back to the row that opened the task, so a keyboard user
keeps their place. The dialog does not restore it on its own.

## RoadmapPage.replaceRow

A checklist write reports the task's fresh view; the roadmap row takes it.

## RoadmapPage.absorbDetails

The sheet's GetTask hands the open task's notes to the form.

## RoadmapPage.setTaskField

A computed key does not survive a dict-literal spread.

## RoadmapPage.saveTask

Assigning people who are not on the task's project pulls them in.
