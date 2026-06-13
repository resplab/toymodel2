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

## Via modelscloud

```r
library(modelscloud)

# Public testing key — fine to use for trying out the examples collection
connect_to_model("examples/toymodel2",
                 access_key = "23b7bab3-118e-4516-b53c-91bca8e0082d")
```

### Light run — synchronous

With the default agent count the simulation returns quickly, so a plain
(blocking) call is all you need:

```r
input  <- get_default_input()   # n_agents = 1000
result <- model_run(input)      # waits, then returns the result
result$total_qaly
```

### Intensive run — asynchronous

For heavier runs — say `n_agents = 1e7` — the simulation can take a while.
Submit it with `async = TRUE`: `model_run()` returns immediately with a *job
handle* instead of blocking, and you fetch the result later.

```r
input <- get_default_input()
input$n_agents <- 1e7           # ten million agents

job <- model_run(input, async = TRUE)   # returns at once; the run continues on the server
```

**Checking progress.** Pass the job handle to `get_async_results()`:

- It returns the **finished result** once the run is done, or the **job handle
  unchanged** if it is still running — test with
  `inherits(x, "pexa_result_async")`.

```r
# Check once (non-blocking):
result <- get_async_results(job)
if (inherits(result, "pexa_result_async")) {
  message("still running — try again shortly")
} else {
  result$total_qaly             # done
}

# Or block and poll automatically until it finishes:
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
