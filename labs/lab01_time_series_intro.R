library(readr)
library(dplyr)
library(tsibble)
library(ggplot2)
library(stringr)

jobs <- read_csv("C:/Users/saura/Downloads/jobs.csv")
jobs <- jobs %>%
  pivot_longer(cols = "2002":"2021") %>%
  mutate(name = as.integer(name)) %>%
  as_tsibble(key = Industry, index = name)

#step1
arts <- jobs %>% 
  filter(Industry == "Arts, entertainment and recreation")

#step2
ggplot(arts, aes(x = name, y = value)) + 
  geom_line() + 
  labs(title = "Arts, Entertainment, and Recreation Jobs",
       x = "Year", 
       y = "Number of Jobs") +
  theme_minimal()

#step3
arts %>%
  ACF(value, lag_max = 48) %>%
  autoplot() +
  labs(title = "ACF for Arts, Entertainment, and Recreation Jobs")

#step4
oil <- jobs %>%
  filter(str_detect(Industry, "oil"))

#step5
ggplot(oil, aes(x = name, y = value)) + 
  geom_line() + 
  labs(title = "Oil Industry Jobs",
       x = "Year", 
       y = "Number of Jobs") +
  theme_minimal()

#step6
oil %>%
  ACF(value, lag_max = 48) %>%
  autoplot() +
  labs(title = "ACF for Oil Industry Jobs")
