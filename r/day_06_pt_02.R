get_input <- function(input_path) {
  df1 <- read.table(input_path, colClasses = "character")
  colnames(df1) <- NULL
  ops <- as.vector(df1[nrow(df1), ])

  widths <- sapply(df1, function(x) max(nchar(x)) + 1)
  df2 <- read.fwf(input_path, widths)
  colnames(df2) <- NULL
  df2[, -ncol(df2)] <- lapply(
    df2[, -ncol(df2)],
    function(x) substr(x, 1, nchar(x) - 1)
  )
  nums <- df2[-nrow(df2), ]

  list("numbers" = nums, "operations" = ops)
}

get_actual_numbers <- function(nums) {
  do.call(rbind, strsplit(nums, "")) |>
    apply(2, paste, collapse = "") |>
    as.integer()
}

compute_sums <- function(data) {
  mask <- data$operations == "+"
  idx <- seq_along(mask)[mask]
  sapply(data$actual_numbers[idx], sum)
}

compute_products <- function(data) {
  mask <- data$operations == "*"
  idx <- seq_along(mask)[mask]
  sapply(data$actual_numbers[idx], prod)
}

compute_total <- function(data) {
  data$actual_numbers <- lapply(data$numbers, get_actual_numbers)
  sums <- compute_sums(data)
  prods <- compute_products(data)
  sum(c(sums, prods))
}

args <- commandArgs(trailingOnly = TRUE)
data <- get_input(args[1])
total <- compute_total(data)
cat(sprintf("Total: %.0f\n", total))
