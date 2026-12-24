# Download Online Retail II (UCI, CC BY 4.0) into data/raw/. Run from the project folder.
url <- "https://archive.ics.uci.edu/static/public/502/online+retail+ii.zip"
dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
if (!file.exists("data/raw/online_retail_II.xlsx")) {
  options(timeout = 600)
  zip_file <- "data/raw/online_retail_ii.zip"
  download.file(url, zip_file, mode = "wb")
  unzip(zip_file, files = "online_retail_II.xlsx", exdir = "data/raw")
  file.remove(zip_file)
}
