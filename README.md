# Marketing A/B Test: Ad vs. Public Service Announcement (PSA)

> **Key finding:** Showing the ad raised conversion from 1.79% (PSA) to 2.55%, a lift of 0.77 percentage points (95% CI: 0.60 to 0.94; p < 0.001), or about 7.7 extra conversions per 1,000 users.

## Business problem  

A company wants to know whether showing its advertisement to users increases the share who buy its product. In an online experiment, users were randomly assigned to see either the ad (treatment) or a neutral public service announcement (PSA, the control), and the outcome recorded was whether each user converted (bought the product).

This project analyzes that experiment to answer three questions: does the ad raise the conversion rate compared with the PSA, by how much, and is the difference large enough to matter? The answers inform whether the ad is worth rolling out.  

## Data  

The data is the [Marketing A/B Testing dataset](https://www.kaggle.com/datasets/faviovaz/marketing-ab-testing) from Kaggle. It contains 588,101 users: 564,577 (96%) in the ad (treatment) group and 23,524 (4%) in the PSA (control) group.

| Column | Type | Description |
| :--- | :--- | :--- |
| `user_id` | Integer | Unique user ID |
| `test_group` | Categorical | `ad` (saw the advertisement) or `psa` (saw only the public service announcement) |
| `converted` | Boolean | Whether the user bought the product |
| `total_ads` | Integer | Number of ads the user saw |
| `most_ads_day` | Categorical | Day of the week the user saw the most ads |
| `most_ads_hour` | Integer | Hour of the day the user saw the most ads |

The primary analysis uses only `test_group` and `converted`. The original file used spaces in column names (e.g. `test group`); these were converted to snake_case. An unnamed row-number column carried no information and was dropped. There were no missing values, and every `user_id` appears once, so there are no duplicate users.  

## Methods  

1. **Data checks.** Verified column types, missing values, and duplicate user IDs. The test assumes each user is an independent observation, so each user must appear once.
2. **Sample ratio mismatch (SRM) check.** Compared the observed group sizes with the 96/4 split (assumed to be the intended allocation) using a chi-square goodness-of-fit test. This ran before the main test because broken assignment would make any group comparison untrustworthy.
3. **Main test.** A two-sided two-proportion test (`prop.test` in R, equivalent to a chi-square test on the 2×2 table) of H₀: the true conversion rates are equal, against H₁: they differ, at α = 0.05. Two-sided because an ad could in principle also lower conversion.
4. **Effect size.** Reported the absolute difference (percentage points), relative lift, extra conversions per 1,000 users, and the 95% confidence interval for the difference. A p-value alone doesn't show whether the effect is big enough to matter, which is the question of practical significance.  

## Results  

| Group | Users | Conversions | Conversion rate |
| :--- | :--- | :--- | :--- |
| PSA (control) | 23,524 | 420 | 1.79% |
| Ad (treatment) | 564,577 | 14,423 | 2.55% |

The SRM check found no sign of a problem (p = 0.9998).  
The ad group converted at 2.55% versus 1.79% for the PSA group, a difference of 0.77 percentage points (about a 43% relative lift). In practical terms, that's roughly 7.7 extra conversions for every 1,000 users reached. The 95% confidence interval for the difference is 0.60 to 0.94 percentage points (p < 0.001), so the interval excludes zero and 'no effect' is not plausible.  

**Full code and output:** [analysis/03_ab_test.md](analysis/03_ab_test.md)  

![Conversion rate by group](reports/figures/conversion_rates.png)  

## Recommendation  

Based on these results, I would recommend rolling out the ad. It raised conversion by about 0.77 percentage points (a 43% relative lift, or roughly 7.7 extra conversions per 1,000 users), and the 95% confidence interval (0.60 to 0.94 pp) excludes zero. Before a final decision, the company should check whether the incremental revenue (extra conversions × value per conversion) exceeds the cost of running the ad, and whether the effect holds over a longer period, since the control was a PSA rather than no ad.

## Limitations

- **Unverified assignment.** The data is from Kaggle, so we can't verify how users were assigned or what the intended split was. We assumed 96/4, and the SRM test shows the data is consistent with that, not that it was the plan.
- **Suspiciously exact split.** The split between ad and psa matches 96/4 almost perfectly, which suggests the proportions were fixed as opposed to independent per-user randomization. This can't be detected by SRM test, which implies the data may not be raw experiment logs.
- **PSA control, not "no ad."** The PSA could itself raise or lower conversion, so the ad's effect compared with showing nothing may differ from the lift measured here.
- **No revenue or cost data.** It is hard to tell whether adopting the ads will translate into more revenue since all we can infer from the data is the conversion rate and not the revenue/profit from this conversion.
- **No test plan.** We don't know the test duration or planned sample size, so we can't check for peeking (stopping early on a good-looking result) or novelty effects (a lift that fades).
- **Non-randomized columns.** `total_ads`, `most_ads_day`, and `most_ads_hour` weren't randomly assigned, so any pattern in them is exploratory and can't be read as causal.
- **Small control group.** At 4% of users, it makes the confidence interval wider than a 50/50 split would. Here it is still precise enough (about ±0.17 pp).

## How to reproduce  

1. Clone the repository and open `ab-testing-marketing.Rproj` in RStudio.
2. Restore the package versions: `renv::restore()`.
3. Download `marketing_AB.csv` from [Kaggle](https://www.kaggle.com/datasets/faviovaz/marketing-ab-testing) (free account required) and save it in `data/raw/`. The raw data is not tracked by Git.
4. Knit the notebooks in `analysis/` in order: `01_load_inspect.Rmd`, `02_srm_check.Rmd`, `03_ab_test.Rmd`.

## Repository structure  

```
├── R/load_data.R      # loads and cleans the data
├── analysis/          # R Markdown notebooks and rendered .md files
├── data/raw/          # put marketing_AB.csv here (not tracked)
├── renv.lock          # exact package versions
└── README.md
```