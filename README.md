# Intergenerational fertility across populations

[Open the map](https://jeremyguez.github.io/nongenetic-trs-map/) accompanying *Beyond Genetic Inheritance: Nongenetic Transmission of Reproductive Success*.

The map covers 121 records from 38 publications. An entry can represent one survey, population, lineage or set of age groups. Some samples overlap. The pooled seven-country ISSP series in Table S1 is used only in Figure 2 and has no marker. Coordinates are approximate geographic anchors, not respondent locations. Click a numbered circle to list nearby records and zoom. Ring segments show the fraction of records in each category. All entries are also available in the searchable list.

## Data

The interactive map reads `data.json`. The downloadable `data.csv` contains the same fields, with quoted multiline cells and blank values for missing fields. Run `python3 check_data.py` to check agreement. To preview locally, run `python3 -m http.server 8000` and open http://localhost:8000. The site uses Leaflet 1.9.4 and OpenStreetMap tiles.

* `ID` identifies a record. Earlier IDs are retained where applicable. Duplicate 33 was removed in favor of 24.
* `corr` contains the reported estimates as text. Consult `type_of_measure`, `pair`, `sampleSize`, `period`, `dataset` and `Notes` before comparing them. A subgroup or decade can differ from the overall sample. Sample sizes can refer to the survey rather than a particular estimate.
* `display_r` is the largest reported intergenerational correlation in the record, preferring total births when both total and surviving or established offspring are reported. It is a signed display statistic, not a pooled estimate. For Johnson and Stokes (1976), the standardized slope in simple linear regression equals the correlation. `strength` is low below 0.10, moderate from 0.10 through 0.20, and high above 0.20. Other measures have no display r and appear in gray.
* `figures` refers to the interactive Figure 1 and the time series in Figure 2. Only the indicated subsets enter the time series. Values from Requena and Reher (2023) are approximate graphical readings. Pullum and Wolf estimates were checked against [working paper Table 3](https://pure.iiasa.ac.at/id/document/81843#page=30).
* For [Murphy (2012)](https://doi.org/10.1002/ajhb.22300), Supplementary Tables 1 and 2 cover 92,898 women aged 45–49 across 83 DHS surveys in 46 countries. The first national Pearson series, `r_total`, relates total births to all siblings. `r_survival` relates children alive at interview to siblings surviving to age 20. The two SE fields are published standard errors. `ever_married_only` identifies the five restricted samples. The values retain the published rounding, so a displayed zero does not establish the underlying sign. Survival does not establish reproduction.

* [Borgerhoff Mulder et al. (2019)](https://doi.org/10.1098/rstb.2018.0076), Table 2, contributes 12 records (IDs 111–122). Each provides correlations for sons and daughters, standard errors and paired sample sizes. The map uses the larger signed correlation. Fieldwork periods and definitions follow the [population descriptions](https://doi.org/10.6084/m9.figshare.8223470.v2) where given. For the Kipsigis, paired sample sizes follow the main results table. The eleven 2009 estimates (IDs 40–50) are separate, including for populations represented in both publications.

Code is distributed under the MIT license. Cite the review and the underlying studies when using these literature estimates.

### Reading a record

Click the author and year in the detail panel to open the publication via its DOI in a new tab. The A+ button next to Reset map or in the open record enlarges the text and widens the panel on desktop. Use A− to return to the standard layout. The DOI lookup in `sources.js` uses the exact citation labels in `data.json`. Run `python check_data.py` after changes to verify coverage.
