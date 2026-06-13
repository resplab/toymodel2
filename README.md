# toymodel2

A minimal, dependency-free **toy policy / economic model** for the
[ModelsCloud](https://github.com/resplab/modelscloud) platform. It runs a small
Monte Carlo cohort simulation, accumulating discounted costs and QALYs —
illustrative only, not a real economic model.

Because runtime grows with the number of simulated agents, this model can be
run **synchronously or asynchronously**.

It implements the standard policy-model API:

| Function | Role |
|---|---|
| `model_run(model_input)` | Run the simulation; `model_input` is expanded onto the simulator via `do.call()` |
| `get_default_input()` | Return a ready-to-use default `model_input` |

**Inputs** (`get_default_input()` returns these defaults; override any of them):

- `n_agents` — number of simulated agents (drives runtime).
- `time_horizon` — number of years each agent is followed.
- `p_event` — yearly probability of an adverse event.
- `cost_event` — cost incurred when an event occurs.
- `cost_annual` — baseline annual cost per agent.
- `utility_well` / `utility_event` — yearly utility without / with an event.
- `discount_rate` — annual discount rate for costs and QALYs.

## Via modelscloud (sync or async)

```r
library(modelscloud)

# Public testing key — fine to use for trying out the examples collection
connect_to_model("examples/toymodel2",
                 access_key = "23b7bab3-118e-4516-b53c-91bca8e0082d")

input <- get_default_input()
input$n_agents <- 1e6        # large run

# Synchronous
result <- model_run(input)

# Asynchronous — submit, then retrieve
job    <- model_run(input, async = TRUE)
result <- get_async_results(job, wait = TRUE)
result$total_qaly
```

`n_agents` and the other controls ride inside `model_input`; the server expands
them with `do.call()`. See the modelscloud "async" vignette for the full
asynchronous workflow.

## Local use

```r
# devtools::load_all() or install, then:
input <- get_default_input()
input$n_agents <- 5000
result <- model_run(input)
result$total_qaly
```
