library(fpp3)
library(tidyverse)

# Step1
stock_data <- gafa_stock

apple_stock <- stock_data %>%
  filter(Symbol == "AAPL" & year(Date) >= 2015)

# Step 2
date_seq <- tibble(Date = seq.Date(from = min(apple_stock$Date), 
                                   to = max(apple_stock$Date), 
                                   by = "day"))


#convert it to a tsibble
regular_apple_stock <- date_seq %>%
  left_join(apple_stock, by = "Date") %>%
  as_tsibble(index = Date) %>%  
  update_tsibble(regular = TRUE)  

# Step 3
apple_training_set <- regular_apple_stock %>%
  filter(year(Date) == 2015)

#step4
apple_test_set <- regular_apple_stock %>%
  filter(between(Date, as.Date("2016-01-01"), as.Date("2016-02-29")))

# Step5

mean_model <- apple_training_set %>%
  model(MEAN(Close))

mean_forecast <- mean_model %>%
  forecast(h = 39)

mean_forecast %>% autoplot(regular_apple_stock) + ggtitle("MEAN Model Forecast")

naive_model <- apple_training_set %>%
  model(NAIVE(Close))

naive_forecast <- naive_model %>%
  forecast(h = 39)

naive_forecast %>% autoplot(regular_apple_stock) + ggtitle("NAIVE Model Forecast")

naive_drift_model <- apple_training_set %>%
  model(NAIVE(Close ~ drift()))

naive_drift_forecast <- naive_drift_model %>%
  forecast(h = 39)

naive_drift_forecast %>% autoplot(regular_apple_stock) + ggtitle("NAIVE with Drift Model Forecast")

# Step 6

naive_results <- naive_forecast %>%
  accuracy(apple_test_set)

mean_results <- mean_forecast %>%
  accuracy(apple_test_set)

naive_drift_results <- naive_drift_forecast %>%
  accuracy(apple_test_set)

# Step 7
rmse_results <- tibble(
  Model = c("Naive", "Mean", "Naive with Drift"),
  RMSE = c(naive_results$RMSE,
           mean_results$RMSE,
           naive_drift_results$RMSE)
)

print(rmse_results)
