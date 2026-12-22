# Figure 2. Intergenerational correlations in progeny size across Western birth cohorts

[PDF](figure2.pdf) · [PNG](figure2.png) · [Point selection](selection.csv) · [Plotted data](figure2.csv) · [Results](results.csv)

## Reproduce the analysis

From the repository root, run `Rscript --vanilla figure2/figure2.R`. The script reads [inputs.csv](inputs.csv) and regenerates all five files linked above. We tested it with R 4.5.2, ggplot2 4.0.2, Cairo graphics and Liberation Sans. Only the plotting step uses ggplot2. Run `install.packages("ggplot2")` in R if needed. The analysis runs offline without the source PDFs.

## Selection

The 88 candidates comprise the [previous 69 estimates](https://github.com/jeremyguez/nongenetic-trs-map/blob/3a1b739ee4d2d59a00f6c39647f63cf81349540b/figure2/figure2.csv) and 19 annual mother–daughter correlations from Dahlberg (2013). The selection table covers these candidates, a subset of the measures and subgroups reported in Table S1.

We used unadjusted correlations between parental and offspring progeny size in Western populations with identifiable or approximately dated offspring cohorts. Sibship size and the respondent’s own number of children provide a corresponding measure. We retained five estimates based on siblings raised together. We counted overlapping samples once and gave priority to female series when both sexes were reported separately. We used age groups starting at 40 years or older and historical estimates of completed or nearly completed fertility.

| Decision | Input estimates | Plotted points |
|---|---:|---:|
| Individual | 33 | 33 |
| Grouped within a series and decade | 37 | 11 |
| Excluded because counts were restricted to surviving relatives or adult children | 17 | 0 |
| Excluded because follow-up ended at age 38 | 1 | 0 |
| Total | 88 | 44 |

Historical proxies include families of university students (Huestis and Maxwell 1932), first marriages lasting at least 15 years (Berent 1953) and births per marriage in 14 parishes (Langford and Wilson 1985). These proxies may miss births. The German series follows Pullum and Wolf (1991, Table 5D) and Murphy (1999, p. 137). The kinship description on p. 407 of Pullum and Wolf is ambiguous.

## Read the selection table

Each row of [selection.csv](selection.csv) gives the original study, population, cohort, coefficient, decision, rationale, source location and DOI. The `id` identifies a candidate within Figure 2. The `s1` field numbers the data rows of Table S1 from 1. The map has its own record IDs.

- `year` and `r` are the reviewed input values. The columns `year_previous`, `r_previous` and `change` track two date revisions, six redigitized coefficients that changed and the newly added Swedish estimates.
- `decision` indicates individual, grouped or excluded. `members` lists all input IDs contributing to a point, separated by plus signs. It matches `ids` in [figure2.csv](figure2.csv). The columns `n_input`, `plotted_year` and `plotted_r` repeat the point information for each member. These fields are empty for excluded rows. Use the 44-row plotted file for statistical analysis.
- `social` marks social sibships, `graphical` marks coefficients read from figures and `indirect` marks dates inferred from other historical information. The input file records the reviewed inclusion decisions in `include` (1 for retained, 0 for excluded).

## Dates, aggregation and trend

Circles mark birth years based on cohorts or age groups. We used cohort midpoints or subtracted age midpoints from survey dates. Triangles mark dates reconstructed from historical information. See `cohort` and `reason` for individual assumptions. The shaded interval (1850–1910) approximates the birth cohorts affected by the fertility transition in Western populations, following [Frejka (2017), section 3.1 and Figure 1](https://www.comparativepopulationstudies.de/index.php/CPoS/article/view/272). This interval does not enter the calculations.

Each study, survey and population defines a separate series. We assigned intact cohorts to calendar decades using their central year (e.g. 1940–1949). Within each series and decade, we plotted the mean assigned year against `tanh(mean(atanh(r)))`, the back-transformed mean Fisher z with equal weights. A single estimate retains its year and coefficient.

Each of the 44 points has equal weight in Spearman’s correlation (ρ = 0.662731) and the descriptive logistic fit. We used nonlinear least squares with a nonnegative growth rate and an upper asymptote constrained to at most 1. The fitted asymptote reaches this bound. The data provide little information about the eventual plateau. The trend is illustrative because the populations and designs vary and several points come from the same study.

## Optional checks of graphical estimates

The publisher PDFs are not redistributed. With Python, PyMuPDF, NumPy, Pillow and SciPy installed, run the following commands on the cited articles.

```sh
python3 figure2/dahlberg.py /path/to/29-9.pdf
python3 figure2/requena.py /path/to/1-s2.0-S1570677X23000254-main.pdf
```

For [Dahlberg (2013)](https://doi.org/10.4054/DemRes.2013.29.9), use the 19 annual mother–daughter estimates for 1940–1958 from the dotted line in Figure 2. The script also reports the alternative father–son series. For [Requena and Reher (2023)](https://doi.org/10.1016/j.ehb.2023.101244), the script prints the nine Pearson coefficients in Figure 3 in chronological order. Both sets of graphical readings are approximate and rounded to three decimals.
