03 – A/B test: ad vs. PSA
================

## Purpose

Does the ad raise the conversion rate compared with the PSA, by how
much, and is the difference large enough to matter?

``` r
library(tidyverse)
library(here)
source(here("R", "load_data.R"))
ab <- load_ab_data()
```

## Hypotheses

- **H0:** the true conversion rates of the ad and PSA groups are equal.
- **H1:** the true conversion rates differ (two-sided, because an ad
  could also lower conversion).

We use a significance level of 0.05.

## Test

A two-proportion test (`prop.test`) compares the conversion rates. `ad`
is put first so the estimated difference is ad minus PSA.

``` r
conv <- ab |>
  group_by(test_group) |>
  summarise(users = n(), conversions = sum(converted)) |>
  arrange(desc(test_group))

ab_test <- prop.test(x = conv$conversions, n = conv$users, correct = FALSE)
ab_test
```

    ## 
    ##  2-sample test for equality of proportions without continuity correction
    ## 
    ## data:  conv$conversions out of conv$users
    ## X-squared = 54.318, df = 1, p-value = 1.705e-13
    ## alternative hypothesis: two.sided
    ## 95 percent confidence interval:
    ##  0.005950932 0.009433974
    ## sample estimates:
    ##     prop 1     prop 2 
    ## 0.02554656 0.01785411

The p-value is about 1.7e-13, so a gap this large would almost never
arise by chance if the ad did nothing. The 95% confidence interval for
the difference is 0.60 to 0.94 percentage points, and it excludes zero.

## Effect size

A p-value does not say how big the effect is, so we also compute the
absolute difference, the relative lift and the extra conversions per
1,000 users.

``` r
rates <- conv$conversions / conv$users   # ad first, psa second
rate_ad  <- rates[1]
rate_psa <- rates[2]

abs_diff <- rate_ad - rate_psa
abs_diff * 100                           # percentage points
```

    ## [1] 0.7692453

``` r
relative_lift <- abs_diff / rate_psa     # relative to the PSA baseline
relative_lift * 100                      # percent
```

    ## [1] 43.08506

``` r
extra_per_1000 <- abs_diff * 1000
extra_per_1000                           # extra conversions per 1,000 users
```

    ## [1] 7.692453

``` r
ab_test$conf.int * 1000                  # 95% CI on the same scale
```

    ## [1] 5.950932 9.433974
    ## attr(,"conf.level")
    ## [1] 0.95

The ad raised conversion by about 0.77 percentage points, a relative
lift of about 43%, or roughly 7.7 extra conversions per 1,000 users
(plausibly 6 to 9).

## Chart

Each bar is a group’s conversion rate, and the error bars are 95%
confidence intervals for each rate. The PSA interval is wider because
that group is much smaller, and the two intervals do not overlap.

``` r
plot_data <- conv |>
  mutate(
    rate  = conversions / users,
    se    = sqrt(rate * (1 - rate) / users),   # standard error of each group's rate
    lower = rate - 1.96 * se,
    upper = rate + 1.96 * se
  )

ggplot(plot_data, aes(x = test_group, y = rate)) +
  geom_col(width = 0.5) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 0.15) +
  scale_y_continuous(labels = scales::percent) +
  labs(
    title = "Conversion rate by group",
    subtitle = "Error bars show 95% confidence intervals",
    x = NULL,
    y = "Conversion rate"
  )
```

![](03_ab_test_files/figure-gfm/conversion%20rate%20plot-1.png)<!-- -->

``` r
ggsave(here("reports", "figures", "conversion_rates.png"),
       width = 6, height = 4, dpi = 150)
```

## Takeaway

The ad very likely increased conversion compared with the PSA. The
effect is statistically clear and plausibly meaningful, but whether it
is profitable depends on revenue and cost, which this dataset does not
contain.
