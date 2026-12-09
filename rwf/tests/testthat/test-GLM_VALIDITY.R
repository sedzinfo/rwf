##########################################################################################
# helpers
##########################################################################################
# Two dimensions of the OCEAN data, E and N, with 4 items each (0 is the missing-data code)
ocean_dimensions <- function() {
  items <- c(paste0("E", 1:4), paste0("N", 1:4))
  df <- df_ocean[1:1000, items]
  df[df == 0] <- NA
  list(df = df, dimensions = data.frame(dimension = substr(items, 1, 1), subquestion_text = items,
                                        key = ifelse(items %in% c("E2", "E4", "N2", "N4"), 1, -1)))
}

# Runs compute_efa_cfa without printing its messages, and returns its result and messages
run_efa_cfa <- function(data, file) {
  messages <- character()
  result <- withCallingHandlers(
    compute_efa_cfa(dimensions = data$dimensions, df_response = data$df, filename = file),
    message = function(m) {
      messages <<- c(messages, conditionMessage(m))
      invokeRestart("muffleMessage")
    }
  )
  list(result = result, messages = messages)
}

model_4_columns <- c("unstandardized", "standardized", "index_cfa", "fit_CFA")
model_5_columns <- c("unstandardized_RI", "RI_u", "standardized_RI", "RI_s", "fit_CFA_RI")

##########################################################################################
# compute_efa_cfa
##########################################################################################
test_that("compute_efa_cfa keeps Model 4 of a dimension whose Model 5 does not converge", {
  data <- ocean_dimensions()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  reference <- run_efa_cfa(data, file)$result
  e <- reference$efa_cfa_models$dimension == "E"
  expect_false(anyNA(reference$efa_cfa_models[e & !is.na(reference$efa_cfa_models$variable), "standardized_RI"]))

  # one iteration is not enough for Model 5 (the model with the random intercept factor RI) of E to converge
  cfa <- lavaan::cfa
  local_mocked_bindings(cfa = function(model, ...) {
    if (startsWith(model, "E=~") && grepl("RI=~", model, fixed = TRUE))
      return(cfa(model, ..., control = list(iter.max = 1)))
    cfa(model, ...)
  }, .package = "lavaan")
  run <- run_efa_cfa(data, file)
  result <- run$result

  expect_true(any(grepl("Model 5 (random intercept) of E is left out: it did not converge", run$messages, fixed = TRUE)))
  # Model 4 of E is kept as it is when Model 5 converges; only the Model 5 columns of E are NA
  expect_equal(result$efa_cfa_models[e, model_4_columns], reference$efa_cfa_models[e, model_4_columns])
  expect_true(all(is.na(result$efa_cfa_models[e, model_5_columns])))
  expect_equal(result$efa_cfa_models[!e, ], reference$efa_cfa_models[!e, ])
  expect_equal(result$cfa_scores, reference$cfa_scores)
  expect_equal(result$cfa_coefficients, reference$cfa_coefficients)
  expect_identical(unique(openxlsx::read.xlsx(file, sheet = "CFA_RI_Coefficients")$dimension), "N")
})

test_that("compute_efa_cfa leaves out the whole CFA of a dimension whose Model 4 fails", {
  data <- ocean_dimensions()
  file <- file.path(withr::local_tempdir(), "efa_cfa.xlsx")
  reference <- run_efa_cfa(data, file)$result

  cfa <- lavaan::cfa
  local_mocked_bindings(cfa = function(model, ...) {
    if (startsWith(model, "E=~") && !grepl("RI=~", model, fixed = TRUE))
      stop("Model 4 failed")
    cfa(model, ...)
  }, .package = "lavaan")
  run <- run_efa_cfa(data, file)
  result <- run$result

  expect_true(any(grepl("Skipping the CFA of E due to an error: Model 4 failed", run$messages, fixed = TRUE)))
  e <- result$efa_cfa_models$dimension == "E"
  expect_true(all(is.na(result$efa_cfa_models[e, c(model_4_columns, model_5_columns)])))
  expect_identical(names(result$cfa_scores), "N")
  expect_equal(result$efa_cfa_models[!e, ], reference$efa_cfa_models[!e, ])
})
