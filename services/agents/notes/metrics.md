# metrics

Prometheus metrics for AI runs. The app's /metrics merges every worker's
metric files when it serves more than one worker (every deployed pod does),
so these appear there; a single-worker server exposes Jac's own only.

## note_run

Count one settled attempt. A metrics failure never touches the run.
