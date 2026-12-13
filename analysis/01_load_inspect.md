01 – Load and inspect the data
================

## Purpose

Before testing anything, we need to know the data is trustworthy. This
notebook loads the raw file and checks its structure, types, missing
values, group sizes and duplicate users. It comes first because test
results are only as reliable as the data behind them.

``` r
library(tidyverse)
library(here)
library(janitor)
```

## Load the data

We read the raw Kaggle file and convert the column names to snake_case
so they are easy to reference. (Later notebooks use the reusable
`load_ab_data()` function in `R/`, which does this and also drops the
row-number column.)

``` r
ab_raw <- read_csv(here("data", "raw", "marketing_AB.csv"), show_col_types = FALSE)
```

    ## New names:
    ## • `` -> `...1`

``` r
ab <- ab_raw |> clean_names()
glimpse(ab)
```

    ## Rows: 588,101
    ## Columns: 7
    ## $ x1            <dbl> 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16…
    ## $ user_id       <dbl> 1069124, 1119715, 1144181, 1435133, 1015700, 1137664, 11…
    ## $ test_group    <chr> "ad", "ad", "ad", "ad", "ad", "ad", "ad", "ad", "ad", "a…
    ## $ converted     <lgl> FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, …
    ## $ total_ads     <dbl> 130, 93, 21, 355, 276, 734, 264, 17, 21, 142, 209, 47, 6…
    ## $ most_ads_day  <chr> "Monday", "Tuesday", "Tuesday", "Tuesday", "Friday", "Sa…
    ## $ most_ads_hour <dbl> 20, 22, 18, 10, 14, 10, 13, 18, 19, 14, 11, 13, 20, 13, …

## Checks

**Structure and types.** There are 588,101 rows and 7 columns.
`converted` is logical (TRUE/FALSE), which is what we want: its mean is
the conversion rate.

``` r
dim(ab)
```

    ## [1] 588101      7

**Missing values.** None of the columns have missing values, so no
imputation or row removal is needed.

``` r
colSums(is.na(ab))
```

    ##            x1       user_id    test_group     converted     total_ads 
    ##             0             0             0             0             0 
    ##  most_ads_day most_ads_hour 
    ##             0             0

**Group sizes.** The groups are very unequal: 564,577 users saw the ad
and 23,524 saw the PSA. We test whether this matches the intended split
in notebook 02.

``` r
ab |> count(test_group)
```

    ## # A tibble: 2 × 2
    ##   test_group      n
    ##   <chr>       <int>
    ## 1 ad         564577
    ## 2 psa         23524

**Duplicate users.** The statistical test assumes each user is an
independent observation, so each user should appear once. The number of
rows equals the number of unique user IDs, so there are no duplicates.

``` r
ab |> summarise(n_rows = n(), n_unique_users = n_distinct(user_id))
```

    ## # A tibble: 1 × 2
    ##   n_rows n_unique_users
    ##    <int>          <int>
    ## 1 588101         588101

## Takeaway

The data is clean: correct types, no missing values, no duplicate users.
It is ready for the sample ratio mismatch check. One thing to carry
forward is the 96/4 imbalance between groups.
