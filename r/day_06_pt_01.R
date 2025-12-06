get_input <- function(input_path) {
  df <- read.table(input_path, colClasses = "character")
  colnames(df) <- NULL
  ops <- as.vector(df[nrow(df), ])
  nums <- sapply(df[-nrow(df), ], as.integer)
  list("numbers" = nums, "operations" = ops)
}

compute_sums <- function(input_data) {
  mask <- input_data$operations == "+"
  apply(input_data$numbers[, mask], 2, sum)
}

compute_products <- function(input_data) {
  mask <- input_data$operations == "*"
  apply(input_data$numbers[, mask], 2, prod)
}

compute_total <- function(input_data) {
  sums <- compute_sums(input_data)
  prods <- compute_products(input_data)
  sum(c(sums, prods))
}

args <- commandArgs(trailingOnly = TRUE)
input_data <- get_input(args[1])
total <- compute_total(input_data)
cat(sprintf("Total: %.0f\n", total))
