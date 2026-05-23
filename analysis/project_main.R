# Load libraries
library(tidyverse)
library(tsibble)
library(fpp3)
library(readr)
library(urca)

#Q1

accident_data <- read_csv("data/accident_UK.csv")
View(accident_data)

# Convert the 'Date' column to Date type and arrange data
accident_data <- accident_data %>%
  mutate(Date = as.Date(Date, format = "%d/%m/%Y")) %>%
  arrange(Date)

# Create a time series object
accident_ts <- accident_data %>%
  as_tsibble(index = Date)

#Q2

# Time plot to visualize the accidents over time
accident_ts %>%
  ggplot(aes(x = Date, y = Total_Accident)) +
  geom_line(color = "blue") +
  labs(title = "Total Accidents Over Time",
       x = "Date", y = "Total Accidents")

# ACF plot to identify autocorrelation in the data
accident_ts %>%
  ACF(Total_Accident) %>%
  autoplot() +
  labs(title = "ACF Plot of Total Accidents",
       x = "Lag", y = "Autocorrelation")

#Q3
# Decomposition 
accident_ts %>%
  model(STL(Total_Accident ~ season(window = "periodic"))) %>%
  components() %>%
  autoplot() +
  labs(title = "STL Decomposition of Total Accidents")

# STL Decomposition to observe trend and seasonality
decomp <- accident_ts %>%
  model(STL(Total_Accident ~ season(window = "periodic"))) %>%
  components()

# Plot the STL decomposition
autoplot(decomp) +
  labs(title = "STL Decomposition of Total Accidents",
       x = "Date", y = "Total Accidents")

# Plot the residuals and perform a Box-Cox transformation 
accident_ts %>%
  features(Total_Accident, features = guerrero) %>%
  pull(lambda_guerrero) -> lambda_value

# Apply the Box-Cox transformation if lambda is significantly different from 1
if(lambda_value != 1) {
  accident_ts <- accident_ts %>%
    mutate(Total_Accident = box_cox(Total_Accident, lambda_value))
  
  # Re-run the STL decomposition on transformed data
  decomp_transformed <- accident_ts %>%
    model(STL(Total_Accident ~ season(window = "periodic"))) %>%
    components()
  
  # Plot the decomposition of transformed data
  autoplot(decomp_transformed) +
    labs(title = "STL Decomposition (Box-Cox Transformed Data)",
         x = "Date", y = "Transformed Total Accidents")
}

#Q4

# Split the data into training and testing sets
train_data <- accident_ts %>%
  filter(year(Date) < 2017)
test_data <- accident_ts %>%
  filter(year(Date) >= 2017)

# Model 1: Naive Forecast
naive_model <- train_data %>%
  model(NAIVE(Total_Accident))

# Model 2: Seasonal Naive Forecast
seasonal_naive_model <- train_data %>%
  model(SNAIVE(Total_Accident ~ lag("week")))  # Assuming weekly seasonality

# Generate Forecasts
naive_forecast <- naive_model %>%
  forecast(h = "1 year")

seasonal_naive_forecast <- seasonal_naive_model %>%
  forecast(h = "1 year")

# Plot the forecasts
autoplot(train_data, Total_Accident) +
  autolayer(naive_forecast, color = "blue") +
  autolayer(seasonal_naive_forecast, color = "red") +
  labs(title = "Naive and Seasonal Naive Forecasts for Total Accidents",
       x = "Date", y = "Total Accidents")


# Evaluate accuracy on test set
accuracy(naive_forecast, test_data)
accuracy(seasonal_naive_forecast, test_data)

# Residual analysis: check residuals for issues
naive_model %>%
  gg_tsresiduals()

seasonal_naive_model %>%
  gg_tsresiduals()

# Model 3: ARIMA
arima_model <- train_data %>%
  model(ARIMA(Total_Accident))

arima_forecast <- arima_model %>%
  forecast(h = "1 year")

# Compare accuracy
accuracy(arima_forecast, test_data)