# PipeMedic

Self-healing data platform on Kubernetes: AI agents that triage and fix pipeline failures.

Pipelines break at 3 a.m. for boring reasons. PipeMedic fixes the boring ones and writes the root cause for the rest.

>  Work in progress.
> 
## The problem

Data teams lose hours every week to pipeline failures that are easy to fix but slow to investigate. The loop is always the same: an alert fires, an engineer opens the logs, finds the cause, then retries, patches or escalates.

Most of these failures fall into a few repeating categories:

- **Transient** — timeouts, out-of-memory, network blips. The fix is a retry, sometimes with more resources.
- **Late or missing upstream data** — the source wasn't ready. The fix is to wait and retry.
- **Schema drift** — a column was added, renamed or changed type upstream. The fix is a small code change.
- **Data quality** — nulls, duplicates, a sudden drop in volume. The fix is to quarantine and alert the data owner.
- **Real bugs** — the only category that truly needs an engineer's brain.

The cost is not just engineer time. Every hour a pipeline stays broken, dashboards go stale, downstream jobs pile up, and business users stop trusting the data. Night and weekend failures often wait until the next morning.

## The solution

PipeMedic treats AI agents as ordinary Kubernetes workloads: they are scheduled, scaled, sandboxed and monitored like any other pod, and they exist only while there is a failure to handle.

| Layer | What it does | Main tools |
| --- | --- | --- |
| 1. Platform | Provisions the cluster, deploys everything through GitOps, collects metrics | Terraform, k3s/kind, ArgoCD, Prometheus, Grafana |
| 2. Data | Ingests a real public dataset, transforms it, loads it, checks its quality | Airflow, Kafka, dbt or DuckDB, Postgres, Great Expectations or dbt tests |
| 3. AI agents | Diagnose failures, fix the safe cases, escalate the rest with a root-cause report | Python, local LLM (Qwen3 4B–8B via vLLM or Ollama), KEDA |

## Quick start

```bash
git clone https://github.com/Shaimae118/pipemedic.git 
cd pipemedic
make up
```

## Results

>  auto-resolve rate, time to resolve, tokens per incident.

## License

MIT

## How the Vélib' API works

```mermaid
flowchart TB
  S["Vélib' stations<br/>~1,500 in Paris area"] -->|report bikes and docks| V["Vélib' central system"]
  V -->|regenerates every minute| G["gbfs.json<br/>index of all feeds"]
  G --> I["station_information.json<br/>name, location, capacity"]
  G --> T["station_status.json<br/>bikes, docks, flags"]
  G --> O["other feeds<br/>system info, etc."]
  P["PipeMedic extract task<br/>(Airflow)"] -->|1. read the index| G
  P -->|2. once a day| I
  P -->|3. every 5 to 10 min| T
```