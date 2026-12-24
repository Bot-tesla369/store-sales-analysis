# Cleaning rules for Online Retail II.
# clean_sales(path) returns three things:
#   sales    - clean product lines (used for every total)
#   unpaired - the same lines before cancelled orders are removed (for the return check)
#   log      - how many rows each rule removes
library(readxl)
library(dplyr)

read_sheets <- function(path) {
  types <- c("text", "text", "text", "numeric", "date", "numeric", "text", "text")
  lapply(excel_sheets(path), function(s) {
    x <- read_excel(path, sheet = s, col_types = types)
    names(x) <- c("invoice", "stock", "description", "quantity",
                  "date", "price", "customer", "country")
    x
  })
}

clean_sales <- function(path) {
  sheets <- read_sheets(path)
  log <- data.frame(rule = "Rows in the two Excel sheets", removed = 0,
                    left = sum(sapply(sheets, nrow)))
  step <- function(d, rule) {
    log <<- rbind(log, data.frame(rule = rule, removed = tail(log$left, 1) - nrow(d),
                                  left = nrow(d)))
    d
  }

  # Both sheets hold 1-9 December 2010. Keep that week only once (from sheet 2).
  d <- bind_rows(filter(sheets[[1]], date < as.POSIXct("2010-12-01", tz = "UTC")),
                 sheets[[2]]) |>
    step("1-9 December 2010 is in both sheets")
  d <- distinct(d) |> step("Exact duplicate lines")
  d <- mutate(d, stock = toupper(stock)) |>
    filter(grepl("^[0-9]{5}", stock)) |>
    step("Not a product (postage, fees, manual, vouchers, tests)")
  d <- filter(d, price > 0) |> step("Price of 0 (stock notes, gifts)")
  unpaired <- d

  # A sale and a later cancellation with the same customer, product, quantity
  # and price are one order that never happened: remove both.
  d <- mutate(d, row = row_number())
  number <- function(x) {
    x |>
      filter(!is.na(customer)) |>
      mutate(q = abs(quantity)) |>
      arrange(date) |>
      group_by(customer, stock, q, price) |>
      mutate(n = row_number()) |>
      ungroup() |>
      select(customer, stock, q, price, n, row, date)
  }
  pairs <- inner_join(number(filter(d, quantity > 0)), number(filter(d, quantity < 0)),
                      by = c("customer", "stock", "q", "price", "n"),
                      suffix = c("_sale", "_cancel")) |>
    filter(date_cancel >= date_sale)
  d <- filter(d, !row %in% c(pairs$row_sale, pairs$row_cancel)) |>
    select(-row) |>
    step("Sale and its exact cancellation (both lines)")

  add_columns <- function(x) {
    mutate(x,
           value = quantity * price,
           cancelled = startsWith(invoice, "C"),
           group = if_else(country == "United Kingdom", "UK", "Other"))
  }
  list(sales = add_columns(d), unpaired = add_columns(unpaired), log = log)
}
