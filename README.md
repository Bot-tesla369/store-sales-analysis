# Store sales analysis

**Who are the best customers, which products sell the most, and how much will the store sell next?**

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="reports/figures/forecast-dark.png">
  <img src="reports/figures/forecast-light.png" alt="Line chart of weekly net sales from December 2009 to December 2011, with peaks before Christmas, and a 12 week forecast with 80% and 95% ranges">
</picture>

**[Open the live dashboard](https://bot-tesla369.github.io/store-sales-analysis/)** · [Read the notebook](notebooks/01_store_sales.ipynb) (R)

**Want this for your business?** [See services and prices](https://bot-tesla369.github.io/services/) · [Ver servicios en español](https://bot-tesla369.github.io/servicios/)

## 3 key results

- **Money is concentrated:** the top 20% of customers bring 76.7% of the sales made to customers with an ID.
- **A small group matters most:** "Best customers" are 20.9% of customers and 74.1% of their sales. Another 26.0% are "Slipping away" (16.4% of sales).
- **Forecast:** on 12 weeks it did not see, the model missed by 12.3% on average. The seasonal simple rule missed by 16.8%.

Net sales in the data: £18.93M. January to November 2011 was 2.7% above the same months of 2010.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="reports/figures/segments-dark.png">
  <img src="reports/figures/segments-light.png" alt="Bar chart of four customer groups: share of customers against share of sales">
</picture>

## Flow

```mermaid
flowchart LR
  A[Excel file from UCI] --> B[Clean]
  B --> C[Sales by month, country, product]
  B --> D[RFM and k-means groups]
  B --> E[Weekly forecast and test]
  C & D & E --> F[Totals in CSV]
  F --> G[Dashboard and figures]
```

## Method

- **Cleaning** (`src/clean.R`): removes the repeated week (1 to 9 December 2010), exact duplicate lines, rows that are not products, and prices of 0.
- **Cancellations:** a sale and a later cancellation with the same customer, product, quantity and price are both removed (so a huge cancelled order never counts), and every other cancellation is subtracted from sales.
- **Customers:** RFM (recency, frequency, money), then k-means on the scaled logs. k = 4.
- **Forecast:** weekly. ARIMA with yearly waves, compared with a naive and a seasonal naive rule on the last 12 full weeks.

<details>
<summary>Cleaning: rows removed by each rule</summary>

| Rule | Removed | Left |
|---|---:|---:|
| Rows in the two Excel sheets | | 1,067,371 |
| 1-9 December 2010 is in both sheets | 22,523 | 1,044,848 |
| Exact duplicate lines | 11,812 | 1,033,036 |
| Not a product (postage, fees, manual, vouchers, tests) | 5,980 | 1,027,056 |
| Price of 0 | 5,928 | 1,021,128 |
| Sale and its exact cancellation (both lines) | 11,980 | 1,009,148 |

</details>

## Limits

- One store and two years: only two Christmas seasons to learn from. The forecast was tested on one season only.
- The model does not know that the shop closes for Christmas. Late December will probably be far below the forecast.
- Customer groups overlap (silhouette 0.36; k = 2 scores higher, 0.43, but only splits big and small buyers).
- 13.6% of sales have no customer ID, so they are not in the groups.
- December 2011 ends on day 9. No cost data, so this is about sales, not profit.

## How to run

```bash
sudo apt install r-base jupyter-nbconvert r-cran-irkernel r-cran-dplyr r-cran-tidyr r-cran-ggplot2 \
  r-cran-readxl r-cran-lubridate r-cran-forecast r-cran-cluster r-cran-jsonlite r-cran-scales
jupyter nbconvert --to notebook --execute --inplace notebooks/01_store_sales.ipynb
```

The notebook downloads the data (about 45 MB) into `data/raw/`, writes the totals to `data/processed/`, and builds `docs/index.html`.

<details>
<summary>Folders</summary>

- `src/`: download, cleaning rules, dashboard template
- `notebooks/`: the analysis, with saved outputs
- `data/processed/`: totals only (no customer rows)
- `reports/figures/`: charts for this page
- `docs/`: the live dashboard

</details>

## Data and license

Chen, D. (2012). *Online Retail II*. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D. License: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The totals here are cleaned and summed from that data. The raw file is not published.

The code is under the [MIT license](LICENSE). The data keeps its source license.

## Authors

**Daniel Venancio Romero** ([@Bot-tesla369](https://github.com/Bot-tesla369)): author. Directed the project and reviews the result. **Claude** (Anthropic, through Claude Code): AI assistant. Wrote code and documentation and checked the results.
