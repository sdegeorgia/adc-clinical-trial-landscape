setwd("~/Desktop/ADC Project")
#install packages for API requests: 
library(httr)
library(jsonlite)
library(tidyverse)


#first step: making the actual API request in R, will be sent to the computer server that has the API
#it will send back a response
#a data request corresponds to a GET request (as opposed to POST and PUT)

#use the GET() function from the httr library, 
#requires a url - specifies the address of the server that the rest is sent to

res <- GET("https://clinicaltrials.gov/api/v2/studies",
           query = list(query.intr = "ADC", 
                        countTotal = "true",
                        pageSize = "1000"))
#output is a list of all the information returned by the API server 

# Response [https://clinicaltrials.gov/api/v2/studies]
# Date: 2026-06-19 10:12 <- date and time of request
# Status: 200 <- 200 = successful request
# Content-Type: application/json <- why we need the jsonlite package!
# Size: 124 kB

#data comes back in raw UniCode format, must convert to JSON format 

data <- fromJSON(rawToChar(res$content))

#how many total trials pulled? 
data$totalCount


#save RDS file: 
saveRDS(data, "raw_data.rds")
