library(fpp3)
library(tidyverse)

# Step 1
gas_prod <- aus_production %>%
  select(Quarter, Gas) %>%
  filter(Quarter > yearquarter("1990 Q1"))

# Step 2
gas_prod %>%
  autoplot(Gas) +
  ggtitle("Time Plot of Gas Production") +
  ylab("Gas Production") +
  xlab("Quarter")

# Step 3
#The time plot of gas production indicates non-stationarity due to:
#Trend: A noticeable upward trend over time, showing a changing mean.
#Seasonality: A recurring yearly pattern, reflecting seasonal behavior.

# Step 4
gas_prod %>%
  gg_tsdisplay(difference(Gas,4), # Seasonal differencing (lag 4 for quarterly data)
               plot_type = "partial")


# Step 5
#The data becomes stationary after seasonal differencing, with the ACF and PACF showing quick decay and the trend eliminated.

# Step 6
gas_prod %>%
  gg_tsdisplay(
    difference(difference(Gas, lag = 4)),
    plot_type = "partial")

#Use the ACF/PACF from part 6 to determine appropriate ARIMA parameters

#Step 7
fit_arimamodel <- gas_prod %>%
  model(
    ARIMA(Gas ~ pdq(1,0,1) + PDQ(1,1,1))
  )

#summary
report(fit_arimamodel)

# Step 8
forecastarima <- fit_arimamodel %>%
  forecast(h = 8) # Forecast for the next 8 quarters (2 years)


# Step 9
forecastarima %>%
  autoplot(gas_prod) +
  ggtitle("ARIMA Forecast of Gas Production") +
  ylab("Gas Production") +
  xlab("Quarter")