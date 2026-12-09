---
name: investigate-pipeline
description: Investigate a Vertex AI pipeline run - find runs, task timeline, task errors and application logs for any pipeline. Use when debugging a pipeline failure, checking run status, or explaining what a run did or why it is slow.
argument-hint: "<pipeline-job-id or console URL or name prefix or \"latest\"> [project] [region]"
---

Investigate a Vertex AI pipeline run. The argument can be a full pipeline job ID, a console URL, a pipeline-name prefix to find the latest run, or "latest".

## Find project and region from disk first

Voi ML pipelines run in `voi-ml` (prod) and `voi-ml-dev` (dev). NEVER scan regions by trial: the pipeline's repo says where it runs. Look it up in the checkout of the repo that owns the pipeline, e.g.:

```bash
grep -rn 'LOCATION\s*=' <repo>/pipelines/pipelines.py     # kfp pipelines: LOCATION constant
grep -rn 'region' <repo>/terraform/                        # terraform-managed pipelines
```

If the repo is not identified yet, ask the user which repo owns the pipeline instead of scanning. Fall back to asking for the region only when no config names it.

## Steps

### 1. Find the pipeline run

```bash
curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  "https://<REGION>-aiplatform.googleapis.com/v1/projects/<PROJECT>/locations/<REGION>/pipelineJobs?orderBy=create_time%20desc&pageSize=50&filter=create_time%3E%22<ISO_START>%22" \
  | jq -r '.pipelineJobs[] | "\(.createTime) \(.state) \(.name | split("/") | last)"'
```

API facts that will bite you otherwise:

- `pageSize` is capped at **100**; larger returns a 400 `Page size should be non-negative and maximum size is 100`.
- A list **without** a `create_time` filter lags badly on projects with frequent scheduled runs — the first page can be entirely 15-minute ingest jobs and older runs never surface. Always bound the window with `filter=create_time>"<ISO_START>"` (URL-encode `>` as `%3E`).
- A `display_name` filter on this endpoint can hang until client timeout. Filter by name **client-side** (grep/jq) after fetching a time-bounded window.
- Job IDs are unique; the display name is not the job ID. Use the full ID (last path segment of `name`) for all GETs.

### 2. Get the task timeline

```bash
curl -s -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  "https://<REGION>-aiplatform.googleapis.com/v1/projects/<PROJECT>/locations/<REGION>/pipelineJobs/<JOB_ID>" \
  | jq -r '.jobDetail.taskDetails[] | [.taskName, .state, .startTime, .endTime, (.executorDetail.containerDetail.mainJob // "" | split("/") | last)] | @tsv'
```

Read it as: which tasks ran, when, for how long, and which are `PENDING`/`RUNNING`/`FAILED`. `NOT_TRIGGERED` tasks are downstream of a failure, not the cause. A long `RUNNING` task is not automatically stuck — compare against the pipeline's usual duration for that task and check its logs for progress before calling it hung.

### 3. Pull the application logs for a task

Each task runs as its own custom job. Worker logs are keyed by that custom job ID under `resource.type="ml_job"`. Always filter by it — unfiltered project logs mix every other pipeline:

```bash
gcloud logging read \
  'resource.type="ml_job" AND resource.labels.job_id="<CUSTOM_JOB_ID>" AND jsonPayload.message:*' \
  --project=<PROJECT> --limit=500 \
  --format="value(timestamp,jsonPayload.message)" --freshness=<COVERS_THE_RUN> | sort
```

- `--freshness` defaults to 1 day; set it to cover the whole run for long jobs.
- Narrow with a second term on the message, e.g. `AND jsonPayload.message:"<error text>"`, rather than pulling everything.

### 4. Report

For a failure:

```markdown
## Pipeline: <job id>
- **When:** <start> to <end> (<duration>)
- **State:** <state>
- **Tasks:** N total, X succeeded, Y failed, Z not triggered

### Failed task
- **Task:** <name>
- **Error:** <error message from taskDetails / first traceback line in logs>

### Logs
<the log lines that carry the cause — not the whole tail>

### Root cause
<one sentence, backed by the evidence above>
```

For a running or finished run, give the task timeline table plus the log evidence for whatever was asked (progress, data used, metrics). Quote the log line that proves each claim; do not infer what a step did from its name alone.

## Notes

- Pipeline definitions live in the owning repo (KFP templates in `europe-kfp.pkg.dev/<PROJECT>/ml-pipelines/`); check the repo's source for what a task actually does before interpreting its logs.
- Long runs: epoch/step progress lines in the training task's logs tell you whether it advances. Recompute the ETA from those lines, not from wall-clock fear.
