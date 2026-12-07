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
