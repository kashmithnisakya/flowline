# metrics

Prometheus metrics for AI runs. The app's /metrics merges every worker's
metric files when it serves more than one worker (every deployed pod does),
so these appear there; a single-worker server exposes Jac's own only.

## note_run

Count one settled attempt. A metrics failure never touches the run.

## metrics

`GET /metrics`, in Prometheus's text format, for whoever scrapes with the
basic-auth user `admin` and the password in `GRAFANA_ADMIN_PASSWORD`. With no
password set the route answers 404: nothing is served to a scraper nobody set
up. On jaclang this was jac-scale's own endpoint; neojac serves none, so the
app declares the route itself.

One process answers with its own counters. Several instances are scraped one
by one.
