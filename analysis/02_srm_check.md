SRM Check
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
n_ad <- sum(ab$test_group == "ad")
n_psa <- sum(ab$test_group == "psa")

chisq.test(x = c(n_ad, n_psa), p = c(0.96, 0.04))
```

    ## 
    ##  Chi-squared test for given probabilities
    ## 
    ## data:  c(n_ad, n_psa)
    ## X-squared = 7.085e-08, df = 1, p-value = 0.9998

A chi-square goodness-of-fit test shows the observed split (96.0% ad,
4.0% PSA) is consistent with an intended 96/4 allocation (p = 0.9998),
so we find no evidence of sample ratio mismatch.

``` r
ab |>
  group_by(test_group) |>
  summarise(
    users = n(),
    conversions = sum(converted),        # TRUE counts as 1
    conversion_rate = mean(converted)
  )
```

    ## # A tibble: 2 × 4
    ##   test_group  users conversions conversion_rate
    ##   <fct>       <int>       <int>           <dbl>
    ## 1 psa         23524         420          0.0179
    ## 2 ad         564577       14423          0.0255
