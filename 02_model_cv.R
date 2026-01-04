# scripts/02_model_cv.R
# Fit Random Forest vs AdaBoost and compare via 10-fold CV log-likelihood

set.seed(536)

library(rpart)
library(adabag)
library(randomForest)

fringe_zone <- readRDS("data/fringe_zone.rds")

# Helper: numerically-stable clipping
clip01 <- function(p, eps = 1e-5) pmin(pmax(p, eps), 1 - eps)

# Build 10 folds
n <- nrow(fringe_zone)
fold_ids <- sample(1:n, n, replace = FALSE)
CV.ind.mat <- matrix(fold_ids, nrow = 10)

# Parameters (tuned)
rf_params <- list(ntree = 700, minsplit = 2, cp = 0.005, mtry = 3)
ab_params <- list(mfinal = 700, minsplit = 8, cp = 0.0001)

CVLL.rf <- 0
CVLL.ab <- 0

for (k in 1:10) {
  test_idx  <- CV.ind.mat[k, ]
  train_idx <- setdiff(1:n, test_idx)

  train.data <- fringe_zone[train_idx, ]
  test.data  <- fringe_zone[test_idx, ]

  model.rf <- randomForest(
    description ~ pitch_type + release_speed + plate_x + plate_z + strike_vs_ball,
    data = train.data,
    ntree = rf_params$ntree,
    mtry  = rf_params$mtry,
    control = rpart.control(minsplit = rf_params$minsplit, cp = rf_params$cp)
  )

  model.ab <- boosting(
    description ~ pitch_type + release_speed + plate_x + plate_z + strike_vs_ball,
    data = train.data,
    mfinal = ab_params$mfinal,
    control = rpart.control(minsplit = ab_params$minsplit, cp = ab_params$cp)
  )

  y <- as.numeric(test.data$description) - 1

  p.rf <- predict(model.rf, newdata = test.data, type = "prob")[, 2]
  p.ab <- predict(model.ab, newdata = test.data)$prob[, 2]

  p.rf <- clip01(p.rf)
  p.ab <- clip01(p.ab)

  CVLL.rf <- CVLL.rf + sum(y * log(p.rf) + (1 - y) * log(1 - p.rf))
  CVLL.ab <- CVLL.ab + sum(y * log(p.ab) + (1 - y) * log(1 - p.ab))
}

cat("10-fold CV Log-Likelihood (Random Forest): ", CVLL.rf, "\n")
cat("10-fold CV Log-Likelihood (AdaBoost):      ", CVLL.ab, "\n")

# Fit final models on full data and save
final.rf <- randomForest(
  description ~ pitch_type + release_speed + plate_x + plate_z + strike_vs_ball,
  data = fringe_zone,
  ntree = rf_params$ntree,
  mtry  = rf_params$mtry,
  control = rpart.control(minsplit = rf_params$minsplit, cp = rf_params$cp)
)

final.ab <- boosting(
  description ~ pitch_type + release_speed + plate_x + plate_z + strike_vs_ball,
  data = fringe_zone,
  mfinal = ab_params$mfinal,
  control = rpart.control(minsplit = ab_params$minsplit, cp = ab_params$cp)
)

saveRDS(final.rf, "data/model_rf.rds")
saveRDS(final.ab, "data/model_ab.rds")
cat("Saved models to data/model_rf.rds and data/model_ab.rds\n")
