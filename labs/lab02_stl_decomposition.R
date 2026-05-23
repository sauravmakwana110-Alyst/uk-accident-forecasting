library(fpp3)
library(tidyverse)
library(readr)
food_prices <- read_csv("C:/Users/saura/Downloads/food_prices (1).csv")
View(food_prices)

new_prices <- food_prices %>%
  mutate(Date = yearmonth(Date)) %>%
  as_tsibble(key = Products, index = Date)

#step1
orange_prices <- new_prices %>%
  filter(Products == "Oranges")
#step2
orange_prices %>% summarise(missing = sum(is.na(Price)))
unique(new_prices$Products)
orange_prices <- new_prices %>%
  filter(Products == "Oranges, per kilogram 3")
nrow(orange_prices)

orange_decomp <- orange_prices %>%
  model(STL(Price ~ season(window = "periodic")))

#step3
components(orange_decomp) %>% autoplot()

#step4
egg_prices <- new_prices %>%
  filter(Products == "Eggs")
egg_prices <- new_prices %>%
  filter(Products == "Eggs, 1 dozen 3")
nrow(egg_prices) 

egg_prices <- egg_prices %>%
  as_tsibble(key = Products, index = Date)

#step5
egg_decomposition <- egg_prices %>%
  model(X_13ARIMA_SEATS(Price ~ x11()))

#step6
components(egg_decomposition) %>%
  autoplot() + ggtitle("X11 Decomposition of Egg Prices")

#step7
#It looks like the Oranges price is effect more by the season as compared to eggs. 