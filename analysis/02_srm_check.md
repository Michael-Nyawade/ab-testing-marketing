02 – Sample ratio mismatch (SRM) check
================

## Purpose

Before comparing the groups, we check that the experiment ran as
planned. If users were not assigned as intended, any comparison between
the groups could be misleading.

``` r
library(tidyverse)
library(here)
source(here("R", "load_data.R"))
ab <- load_ab_data()
```

## Method

We use a chi-square goodness-of-fit test that compares the observed
group sizes with the intended 96/4 split. There is no documentation of
the intended split, so 96/4 is assumed from the observed sizes.

- **H0:** each user had a 96% chance of seeing the ad and a 4% chance of
  seeing the PSA (the experiment ran as planned).
- **H1:** assignment did not follow that split.

Unlike the main test, here we *hope not* to reject H0.

``` r
n_ad  <- sum(ab$test_group == "ad")
n_psa <- sum(ab$test_group == "psa")

chisq.test(x = c(n_ad, n_psa), p = c(0.96, 0.04))
```

    ## 
    ##  Chi-squared test for given probabilities
    ## 
    ## data:  c(n_ad, n_psa)
    ## X-squared = 7.085e-08, df = 1, p-value = 0.9998

## Result

The p-value is 0.9998, so there is no evidence of a mismatch. The
observed split is consistent with 96/4. The p-value is almost 1 because
the counts match the planned split almost exactly, which suggests fixed
proportions rather than independent coin flips (see Limitations in the
README).

## A first look at conversion by group

This is descriptive only. Whether the gap is larger than chance is
tested in notebook 03.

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

## Takeaway

No sign of assignment problems, so the group comparison can go ahead.
