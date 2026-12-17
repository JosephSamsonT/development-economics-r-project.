# Age and Life Satisfaction in Albania (LSMS 2012)

Data project for the course EC2303, Intermediate Development Economics.

## Research question

Is there a link between age and how satisfied people are with their current life?

This is a descriptive and correlational analysis, not a causal one. A relationship between age and life satisfaction could reflect many underlying factors unrelated to aging itself, such as income, health, generational or cohort effects, or survivorship (less satisfied people may on average not live as long). The analysis describes the relationship as it appears in the data, without making causal claims.

## Data

Living Standards Measurement Study (LSMS), Albania, 2012. Two household survey modules:

- `Modul_7_Subjective_Poverty.sav`: one row per respondent, including the question "Satisfied with current life" (`M7_Q10`).
- `Modul_1A_householdroster.sav`: one row per household member, including age.

The two files are linked at the individual level using the shared identifiers `psu`, `hh` and `idcode`.

## Method

Written in R using only base R and the `foreign` package (for reading SPSS `.sav` files).

The script (`Code/Analysis.R`):

1. Loads and cleans both datasets, recoding the satisfaction variable into a numeric scale and removing non-answers ("Don't know" / "Refuse to answer").
2. Merges the two datasets on the shared household/respondent identifiers.
3. Produces descriptive statistics and satisfaction by age group.
4. Calculates Pearson and Spearman correlations between age and life satisfaction.
5. Fits two regression models: a simple linear model and a quadratic model (age + age squared), since wellbeing research often finds a U shaped relationship with age that a straight line can mask.
6. Generates three figures: average satisfaction by age group, an age vs. satisfaction scatter plot with a regression line, and an age distribution by satisfaction category.

The analysis is fully reproducible: running `Analysis.R` end to end regenerates every table and figure in `Output/` from the raw data in `Input/`.

## Repository structure

```
DataProject/
├── Code/
│   └── Analysis.R
├── Input/
│   ├── Modul_1A_householdroster.sav
│   └── Modul_7_Subjective_Poverty.sav
├── Output/
│   ├── merged_age_satisfaction_data.csv
│   ├── table1_descriptive_statistics.csv
│   ├── table2_satisfaction_by_agegroup.csv
│   ├── table3_correlations.csv
│   ├── table4_regression_linear.txt
│   ├── table5_regression_quadratic.txt
│   ├── figure1_satisfaction_by_agegroup.png
│   ├── figure2_age_vs_satisfaction_scatter.png
│   └── figure3_age_distribution_by_satisfaction.png
└── Presentation/
    └── Presentation - Intermediate Development Economics.pptx
```

## How to run

1. Open `Code/Analysis.R`.
2. Update the file path on the `setwd()` line to wherever you have saved the `DataProject` folder (use forward slashes, including on Windows).
3. Run the whole script. All tables and figures will be written to `Output/`.

No packages beyond base R and `foreign` are required.
