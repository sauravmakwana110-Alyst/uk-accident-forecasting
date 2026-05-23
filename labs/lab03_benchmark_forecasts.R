library(fpp3)
library(tidyverse)
library(readr)

food_prices <- read_csv("C:/Users/saura/Downloads/food_prices (1).csv")
View(food_prices)

#step1
new_prices <- food_prices %>%
  mutate(Date = yearmonth(Date)) %>%
  as_tsibble(key = Products, index = Date)

Egg_prices <- new_prices %>% filter(Products == "Eggs")

Egg_prices <- new_prices %>%
  filter(Products == "Eggs, 1 dozen 3")

#Step2,3
mean <- Egg_prices %>%
  model(MEAN(Price))

mean %>% forecast(h = 36) %>% autoplot(Egg_prices)

Naive <- Egg_prices %>% model(NAIVE(Price))
Naive %>% forecast(h = 36) %>% autoplot(Egg_prices)

Naive <- Egg_prices %>% model(NAIVE(Price ~ drift()))
Naive %>% forecast(h = 12) %>% autoplot(Egg_prices)

#step4
#I believe that naive drift sets best for the forecast.

#step5
orange_prices <- new_prices %>% filter(Products == "Oranges, per kilogram 3")

#step6,7
# Seasonal Naive forecast for oranges
seasonaln_orange <- orange_prices %>% model(SNAIVE(Price))


seasonaln_orange_forecast <- seasonaln_orange %>% forecast(h = 36)


autoplot(seasonaln_orange_forecast, orange_prices) +
  ggtitle("Seasonal Naive Forecast for Oranges (Next 3 Years)") +
  ylab("Price")


seasonaln_orange %>% gg_tsresiduals()

seasonaln_orange %>% augment() %>%
  features(.innov, ljung_box, lag = 10, dof = 0)

# STL decomposition and Naive forecast on seasonally adjusted data
fit_dcmp_orange <- orange_prices %>%
  model(stlf = decomposition_model(
    STL(Price ~ season(window = "periodic")),
    NAIVE(season_adjust)
  ))

fit_dcmp_orange_forecast <- fit_dcmp_orange %>% forecast(h = 36)

autoplot(fit_dcmp_orange_forecast, orange_prices) +
  ggtitle("STL Decomposition and Naive Forecast for Oranges (Next 3 Years)") +
  ylab("Price")

#step8
#I believe stl and naive is better.