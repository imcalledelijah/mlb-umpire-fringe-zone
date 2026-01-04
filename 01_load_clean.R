# scripts/01_load_clean.R
# Load + clean MLB pitch data and construct the fringe-zone dataset

set.seed(536)

infile <- "data/baseball.csv"
stopifnot(file.exists(infile))

baseball_data <- read.csv(infile)

# Drop index column if present
if ("X" %in% names(baseball_data)) {
  baseball_data <- subset(baseball_data, select = -X)
}

# Keep rows with pitch location
baseball_data <- na.omit(baseball_data)

# Filter to a reasonable plate region
final_data <- baseball_data[
  baseball_data$plate_x <=  1.3 & baseball_data$plate_x >= -1.3 &
  baseball_data$plate_z <=  4.0 & baseball_data$plate_z >=  0.7, ]

# Define a "fringe zone" ring around the strike zone
fringe_zone <- final_data[
  ((final_data$plate_x <=  1.0 & final_data$plate_x >=  0.9 &
    final_data$plate_z <=  3.4 & final_data$plate_z >=  1.4)) |
  ((final_data$plate_x <=  0.9 & final_data$plate_x >= -0.9 &
    final_data$plate_z <=  1.7 & final_data$plate_z >=  1.4)) |
  ((final_data$plate_x <= -0.9 & final_data$plate_x >= -1.0 &
    final_data$plate_z <=  3.4 & final_data$plate_z >=  1.4)) |
  ((final_data$plate_x <=  0.9 & final_data$plate_x >= -0.9 &
    final_data$plate_z <=  3.4 & final_data$plate_z >=  3.1)), ]

# Engineer count-scenario feature
fringe_zone$strike_vs_ball <- "control"
fringe_zone$strike_vs_ball[fringe_zone$balls == 3 & fringe_zone$strikes <= 1] <- "advantage_batter"
fringe_zone$strike_vs_ball[fringe_zone$balls <= 2 & fringe_zone$strikes == 2] <- "advantage_pitcher"
fringe_zone$strike_vs_ball[fringe_zone$balls == 3 & fringe_zone$strikes == 2] <- "full_count"

# Factor conversions
fringe_zone$description    <- as.factor(fringe_zone$description)
fringe_zone$pitch_type     <- as.factor(fringe_zone$pitch_type)
fringe_zone$strike_vs_ball <- as.factor(fringe_zone$strike_vs_ball)

# Save for downstream scripts
saveRDS(final_data,  file = "data/final_data.rds")
saveRDS(fringe_zone, file = "data/fringe_zone.rds")
cat("Wrote data/final_data.rds and data/fringe_zone.rds\n")
