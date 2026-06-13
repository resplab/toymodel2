# toymodel2 — a minimal example POLICY / economic model for ModelsCloud.
#
# Demonstrates the standard policy-model API expected by modelscloud:
#   - model_run(model_input) : expands model_input onto the simulator via
#                              do.call(); callable sync OR async from the client
#   - get_default_input()     : a ready-to-use default model_input
#
# The "model" is a trivial Monte Carlo cohort simulation with no external
# dependencies. It is a template, not a real economic model.

#' @importFrom stats runif
NULL

# Internal simulator. Each agent is followed for `time_horizon` years; in each
# year an adverse event may occur with probability `p_event`, incurring
# `cost_event` and lowering that year's utility. Annual costs and QALYs are
# discounted and accumulated across all agents.
#
# Runtime scales with n_agents * time_horizon, so large runs are slow — which
# is exactly when a caller would choose asynchronous execution.
.simulate <- function(n_agents      = 1000,
                      time_horizon  = 20,
                      p_event       = 0.02,
                      cost_event    = 15000,
                      cost_annual   = 1200,
                      utility_well  = 0.90,
                      utility_event = 0.60,
                      discount_rate = 0.03,
                      seed          = NULL) {
  if (!is.null(seed)) set.seed(seed)

  disc <- 1 / (1 + discount_rate) ^ (seq_len(time_horizon) - 1)

  total_cost <- 0
  total_qaly <- 0
  n_events   <- 0L

  for (i in seq_len(n_agents)) {
    events  <- runif(time_horizon) < p_event
    n_events <- n_events + sum(events)
    yearly_cost <- cost_annual + events * cost_event
    yearly_util <- ifelse(events, utility_event, utility_well)
    total_cost <- total_cost + sum(yearly_cost * disc)
    total_qaly <- total_qaly + sum(yearly_util * disc)
  }

  list(
    n_agents       = n_agents,
    time_horizon   = time_horizon,
    n_events       = n_events,
    total_cost     = total_cost,
    total_qaly     = total_qaly,
    cost_per_agent = total_cost / n_agents,
    qaly_per_agent = total_qaly / n_agents
  )
}

#' Run the toy policy/economic model
#'
#' `model_input` is a named list whose elements are arguments of the internal
#' simulator (e.g. `n_agents`, `time_horizon`, `p_event`, `seed`); it is
#' expanded onto those parameters via `do.call()`. This is the universal
#' single-`model_input` pattern: scalar controls such as `n_agents` ride inside
#' `model_input` rather than being separate function arguments.
#'
#' Because runtime grows with `n_agents`, this model is a good candidate for
#' asynchronous execution from the client (`model_run(..., async = TRUE)` in
#' modelscloud); the model code itself is identical either way.
#'
#' @param model_input Named list of simulator arguments. If `NULL`, the
#'   built-in defaults are used.
#'
#' @return A named list of summary results (costs, QALYs, event counts).
#' @export
model_run <- function(model_input = NULL) {
  if (is.null(model_input)) model_input <- list()
  do.call(.simulate, model_input)
}

#' Default input for the toy policy/economic model
#'
#' Returns a ready-to-use `model_input` for [model_run()]. Adjust any element
#' before calling, e.g. `x <- get_default_input(); x$n_agents <- 1e6;
#' model_run(x)`.
#'
#' @return A named list of default simulator parameters.
#' @export
get_default_input <- function() {
  list(
    n_agents      = 1000,
    time_horizon  = 20,
    p_event       = 0.02,
    cost_event    = 15000,
    cost_annual   = 1200,
    utility_well  = 0.90,
    utility_event = 0.60,
    discount_rate = 0.03
  )
}
