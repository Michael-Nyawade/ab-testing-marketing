A/B Test
================

``` r
library(tidyverse)
library(here)
source(here("R", "load_data.R"))
```

``` r
ab <- load_ab_data()
```

    ## New names:
    ## • `` -> `...1`

``` r
conv <- ab |>
  group_by(test_group) |>
  summarise(users = n(), conversions = sum(converted)) |>
  arrange(desc(test_group))   # "ad" first, so the difference is ad minus psa

prop.test(x = conv$conversions, n = conv$users, correct = FALSE)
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

``` r
rates <- conv$conversions / conv$users   # ad first, psa second
rate_ad  <- rates[1]
rate_psa <- rates[2]

abs_diff <- rate_ad - rate_psa
abs_diff * 100                           # percentage points
```

    ## [1] 0.7692453

``` r
relative_lift <- abs_diff/rate_psa               # difference divided by the baseline (PSA) rate
relative_lift * 100                      # as a percentage
```

    ## [1] 43.08506

``` r
extra_per_1000 <- abs_diff * 1000             # extra conversions per 1,000 users
extra_per_1000
```

    ## [1] 7.692453

``` r
ab_test <- prop.test(x = conv$conversions, n = conv$users, correct = FALSE)
ab_test$conf.int * 1000   # CI in extra conversions per 1,000 users
```

    ## [1] 5.950932 9.433974
    ## attr(,"conf.level")
    ## [1] 0.95
