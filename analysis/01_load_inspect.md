Load and Inspect the Data
================

``` r
library(tidyverse)
library(here)
library(janitor)
```

``` r
# load and preview data
ab_raw <- read_csv(here("data", "raw", "marketing_AB.csv"))
```

    ## New names:
    ## Rows: 588101 Columns: 7
    ## ── Column specification
    ## ──────────────────────────────────────────────────────── Delimiter: "," chr
    ## (2): test group, most ads day dbl (4): ...1, user id, total ads, most ads hour
    ## lgl (1): converted
    ## ℹ Use `spec()` to retrieve the full column specification for this data. ℹ
    ## Specify the column types or set `show_col_types = FALSE` to quiet this message.
    ## • `` -> `...1`

``` r
glimpse(ab_raw)
```

    ## Rows: 588,101
    ## Columns: 7
    ## $ ...1            <dbl> 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, …
    ## $ `user id`       <dbl> 1069124, 1119715, 1144181, 1435133, 1015700, 1137664, …
    ## $ `test group`    <chr> "ad", "ad", "ad", "ad", "ad", "ad", "ad", "ad", "ad", …
    ## $ converted       <lgl> FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE…
    ## $ `total ads`     <dbl> 130, 93, 21, 355, 276, 734, 264, 17, 21, 142, 209, 47,…
    ## $ `most ads day`  <chr> "Monday", "Tuesday", "Tuesday", "Tuesday", "Friday", "…
    ## $ `most ads hour` <dbl> 20, 22, 18, 10, 14, 10, 13, 18, 19, 14, 11, 13, 20, 13…

``` r
# Standardize to snake_case so columns are easy to reference.
ab <- ab_raw |> clean_names()

dim(ab)
```

    ## [1] 588101      7

``` r
# Check for missing values
colSums(is.na(ab))
```

    ##            x1       user_id    test_group     converted     total_ads 
    ##             0             0             0             0             0 
    ##  most_ads_day most_ads_hour 
    ##             0             0

``` r
ab |> count(test_group)
```

    ## # A tibble: 2 × 2
    ##   test_group      n
    ##   <chr>       <int>
    ## 1 ad         564577
    ## 2 psa         23524

``` r
# Each user should appear once; repeats would break independence
ab |> summarise(n_rows = n(), n_unique_users = n_distinct(user_id))
```

    ## # A tibble: 1 × 2
    ##   n_rows n_unique_users
    ##    <int>          <int>
    ## 1 588101         588101
