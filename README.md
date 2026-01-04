# MLB Umpire Bias in the Fringe Zone (Borderline Pitches)

## Overview
Do umpires become more likely to call a borderline pitch a **strike** depending on the count?

This project isolates *borderline* calls by defining a **fringe zone** around the strike-zone boundary and
models called-strike probability using two non-linear classifiers:
- **Random Forest**
- **AdaBoost** (via `adabag::boosting`)

Models are compared using **10-fold cross-validated log-likelihood**, then used to simulate four count
scenarios while holding pitch characteristics fixed.

## Data
`data/baseball.csv` (included in this repository). Key fields used:
- `description` (response): `called_strike` vs `ball`
- Pitch features: `pitch_type`, `release_speed`, `plate_x`, `plate_z`
- Count features: `balls`, `strikes`

## Method
1. **Filter** to a reasonable plate region (|plate_x| ≤ 1.3, 0.7 ≤ plate_z ≤ 4.0) and remove missing pitch locations.
2. **Define the fringe zone** as a thin ring around the strike zone boundary (see plots).
3. **Feature engineering**: create a categorical `strike_vs_ball` variable representing four scenarios:
   - `control`
   - `advantage_batter` (3 balls, ≤1 strike)
   - `advantage_pitcher` (≤2 balls, 2 strikes)
   - `full_count` (3 balls, 2 strikes)
4. **Modeling + CV**: fit Random Forest and AdaBoost; compare via 10-fold CV log-likelihood.
5. **Scenario simulation**: set `strike_vs_ball` to each scenario for *all* pitches in the fringe zone and
   compute the mean predicted strike probability.

## Results (high level)
Run the analysis to reproduce exact values. In the original analysis, scenario probabilities were very close,
suggesting limited evidence of systematic count-based bias **within the defined fringe zone**.

## Reproduce
Open and knit:
- `analysis/mlb-umpire-analysis.Rmd`

Or run scripts in order:
- `scripts/01_load_clean.R`
- `scripts/02_model_cv.R`
- `scripts/03_scenario_sim.R`

## Notes / Limitations
- Results depend on how the **fringe zone** is defined.
- This setup evaluates count effects **conditional on pitch type, speed, and location** in borderline areas.
- Additional covariates (catcher framing, umpire ID, batter/pitcher handedness, etc.) could refine the analysis.
