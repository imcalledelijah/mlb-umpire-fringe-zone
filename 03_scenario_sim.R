# scripts/03_scenario_sim.R
# Use the final AdaBoost model to simulate count scenarios

set.seed(536)

library(adabag)

fringe_zone <- readRDS("data/fringe_zone.rds")
model.ab    <- readRDS("data/model_ab.rds")

scenario_prob <- function(label) {
  d <- fringe_zone
  d$strike_vs_ball <- factor(label, levels = levels(fringe_zone$strike_vs_ball))
  mean(predict(model.ab, newdata = d)$prob[, 2])
}

probs <- data.frame(
  scenario = c("control", "advantage_batter", "advantage_pitcher", "full_count"),
  prob_called_strike = c(
    scenario_prob("control"),
    scenario_prob("advantage_batter"),
    scenario_prob("advantage_pitcher"),
    scenario_prob("full_count")
  )
)

print(probs)
write.csv(probs, "figures/scenario_probabilities.csv", row.names = FALSE)
cat("Wrote figures/scenario_probabilities.csv\n")
