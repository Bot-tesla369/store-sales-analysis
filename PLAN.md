# Plan: Store sales analysis

**Question:** Who are the best customers, which products sell the most, and how much will the store sell next?

**Who can use it:** any shop with a sales file.

## Data
- [Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii), UCI Machine Learning Repository. About 1 million sales rows from a UK online gift store, December 2009 to December 2011. License: CC BY 4.0.

## Steps
- [x] 1. Load and clean: cancellations, duplicates, missing customers, rows that are not products.
- [x] 2. Describe sales by month, country and product.
- [x] 3. Group customers with RFM (recency, frequency, money) and k-means (basic machine learning).
- [x] 4. Forecast sales and compare the model with a simple rule on data it did not see.
- [x] 5. Build the report and the dashboard.
- [x] 6. Write the results and the limits.

## Main risk
Two years of data is short for a yearly pattern. The forecast needs a wide range, not one number.
