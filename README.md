# Intergenerational fertility across populations

[Open the map](https://jeremyguez.github.io/nongenetic-trs-map/) accompanying *Beyond Genetic Inheritance: Nongenetic Transmission of Reproductive Success*.

The map covers 122 records from 39 publications. An entry can represent one survey, population, lineage or set of age groups. Some samples overlap. The pooled seven-country ISSP series in Table S1 has no marker and is excluded from Figure 2. Coordinates are approximate geographic anchors, not respondent locations. Click a numbered circle to list nearby records and zoom. Ring segments show the fraction of records in each category. All entries are also available in the searchable list.

## Map locations

The `map_location` field describes what each marker represents. Records with only a country location share a central point, including when the sample covers a particular social group. A country marker does not imply a nationally representative sample. Records with a more specific location use the site, survey location or a representative point in the study area. Multiple sites contributing to one estimate receive one marker. Zooming separates nearby sites while keeping records at identical coordinates together.

Country and administrative centres use [Natural Earth boundaries and lakes](https://www.naturalearthdata.com/downloads/10m-cultural-vectors/) at 1:10m. We calculated area centroids in a local Lambert azimuthal equal-area projection, moving offshore points to nearby land within the relevant boundary. We used the main landmass for the contiguous USA, Great Britain, metropolitan France, mainland Spain, Norway and Australia. West Germany uses the western states. The S-Leut genealogy (ID 22) has a US marker because the paper does not identify a single study colony.

Historical and field samples use the geography described in the linked studies. For example, the two historical Québec series use the St. Lawrence Valley, distinct from Saguenay–Lac-Saint-Jean. [Rotering (2017)](https://hlcs.nl/article/download/9347/9842) covers multiple parishes mainly in the Sundsvall and Skellefteå regions. The [comparative population studies (2010)](https://sites.santafe.edu/~bowles/CurrentAnthropology2010.pdf) and [2019 supplement](https://doi.org/10.6084/m9.figshare.8223470.v2) describe field sites and regional populations. Regional markers indicate approximate coverage. Village markers identify settlements, never individual homes.

## Data

The interactive map reads `data.json`. The downloadable `data.csv` contains the same fields, with quoted multiline cells and blank values for missing fields. Run `python3 check_data.py` to check agreement. To preview locally, run `python3 -m http.server 8000` and open http://localhost:8000. The site uses Leaflet 1.9.4 and OpenStreetMap tiles.

* `ID` identifies a record. Earlier IDs are retained where applicable. Duplicate 33 was removed in favor of 24.
* `corr` contains the reported estimates as text. Consult `type_of_measure`, `pair`, `sampleSize`, `period`, `dataset` and `Notes` before comparing them. A subgroup or decade can differ from the overall sample. Sample sizes can refer to the survey rather than a particular estimate.
* `display_r` is the largest reported intergenerational correlation in the record, preferring total births when both total and surviving or established offspring are reported. It is a signed display statistic, not a pooled estimate. For Johnson and Stokes (1976), the standardized slope in simple linear regression equals the correlation. `strength` is low below 0.10, moderate from 0.10 through 0.20, and high above 0.20. Other measures have no display r and appear in gray.
* `figures` refers to the interactive Figure 1 and the time series in Figure 2. Only the indicated subsets enter the time series. Values from Requena and Reher (2023) are approximate graphical readings. [Pullum and Wolf (1991), Tables 5A–5E](https://doi.org/10.2307/2061464), report estimates for Hungary, the USA, Canada, Germany and Israel, respectively.
* [Anderton et al. (1987)](https://doi.org/10.2307/2061386), Table 2, report fertility categories. Murphy (1999, pp. 127–128) calculated the χ² statistics from those tables. Record 109 remains gray.
* [Darlu (2019)](https://doi.org/10.3917/adh.138.0119), Table 4, counts children who became parents. The full-sample correlations are 0.145 on the husband’s side and 0.130 on the wife’s side. Record 29 uses the highest reported correlation, 0.359 for a subgroup of 76 unions (pp. 135–136).
* For [Murphy (2012)](https://doi.org/10.1002/ajhb.22300), Supplementary Tables 1 and 2 cover 92,898 women aged 45–49 across 83 DHS surveys in 46 countries. The first national Pearson series, `r_total`, relates total births to all siblings. `r_survival` relates children alive at interview to siblings surviving to age 20. The two SE fields are published standard errors. `ever_married_only` identifies the five restricted samples. The values retain the published rounding, so a displayed zero does not establish the underlying sign. Survival does not establish reproduction.

* [Dahlberg (2013)](https://doi.org/10.4054/DemRes.2013.29.9), p. 239, reports approximate correlations across Swedish birth cohorts (father–son ≈0.06 and mother–daughter ≈0.10). Record 123 uses the larger of these two rounded values for classification. The dotted curves in Figures 1 and 2 of the source show the intergenerational estimates. Neither value is a pooled estimate.

* [Borgerhoff Mulder et al. (2019)](https://doi.org/10.1098/rstb.2018.0076), Table 2, contributes 12 records (IDs 111–122). Each provides correlations for sons and daughters, standard errors and paired sample sizes. The map uses the larger signed correlation. Fieldwork periods and definitions follow the [population descriptions](https://doi.org/10.6084/m9.figshare.8223470.v2) where given. For the Kipsigis, paired sample sizes follow the main results table. The eleven 2009 estimates (IDs 40–50) are separate, including for populations represented in both publications.

Code is distributed under the MIT license. Cite the review and the underlying studies when using these literature estimates.

### Reading a record

Click the author and year in the detail panel to open the publication via its DOI in a new tab. The A+ button next to Reset map or in the open record enlarges the text and widens the panel on desktop. Use A− to return to the standard layout. The DOI lookup in `sources.js` uses the exact citation labels in `data.json`. Run `python check_data.py` after changes to verify coverage.

## Reproducing Figure 2

[View the PDF](figure2/figure2.pdf) or [download the PNG](figure2/figure2.png). The [selection table](figure2/selection.csv) tracks all 88 candidate estimates. We retained 70 estimates from 16 studies, yielding [44 plotted points](figure2/figure2.csv) after grouping by birth decade. Spearman’s ρ is 0.663.

![Parent–offspring correlations in progeny size by birth cohort in Western populations](figure2/figure2.png)

Run the [R script](figure2/figure2.R) from the repository root with ggplot2, Cairo graphics and the Liberation Sans font installed. See the [analysis notes](figure2/README.md) for eligibility criteria, historical proxies, digitization and the curve fit.

```sh
Rscript --vanilla figure2/figure2.R
```
