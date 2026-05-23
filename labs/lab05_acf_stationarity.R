library(fpp3)
library(tidyverse)

#step1
# Filter the data for AAPL and for the year 2017
apple_2017 <- gafa_stock %>%
  filter(Symbol == "AAPL" & year(Date) == 2017) %>%
  as_tsibble(index = Date)

#step2
# Time plot for the Close column
autoplot(apple_2017, Close) +
  labs(title = "Apple Stock Close Price in 2017", y = "Close Price", x = "Date")

#step3
# Plot the ACF of Close
apple_2017 %>%
  ACF(Close) %>%
  autoplot() +
  labs(title = "ACF of Apple Stock Close Price in 2017")

#step4
#The ACF plot of the Close price shows a slow decay, indicating that the data is non-stationary due to a trend component.

#step5
# Create a "diff" column for the first difference
apple_2017 <- apple_2017 %>%
  mutate(diff = difference(Close))

#step6
# Time plot for the differenced Close column
autoplot(apple_2017, diff) +
  labs(title = "Differenced Apple Stock Close Price in 2017", y = "Differenced Close Price", x = "Date")

# Plot the ACF of the differenced data
apple_2017 %>%
  ACF(diff) %>%
  autoplot() +
  labs(title = "ACF of Differenced Apple Stock Close Price in 2017")

#step7
#The ACF plot of the differenced Close price shows a rapid decay, indicating that the differenced data is now stationary.

#step8
# Ensure the tsibble is regular
apple_2017 <- apple_2017 %>%
  tsibble::update_tsibble(regular = TRUE) %>%
  fill_gaps(Close = NA)  # Fill gaps with NA for now

#fill missing values 
apple_2017 <- apple_2017 %>%
  mutate(Close = tidyr::replace_na(Close, 0))

# Apply the ETS model to the modified dataset
ets_model <- apple_2017 %>%
  model(ETS(Close ~ error("A") + trend("A") + season("N")))

# Generate the forecast
ets_forecast <- ets_model %>%
  forecast(h = "3 months")

#step9
# Plot the forecast
ets_forecast %>%
  autoplot(apple_2017) +
  labs(title = "ETS Forecast for Apple Stock Close Price", y = "Close Price", x = "Date")
