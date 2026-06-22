setwd("~/Desktop/ADC Project")
library(tidyverse)

data <- readRDS("raw_data.rds")


phases <- data$studies$protocolSection$designModule$phases
conditions <- data$studies$protocolSection$conditionsModule$conditions
keywords <- data$studies$protocolSection$conditionsModule$keywords
interventions <- data$studies$protocolSection$armsInterventionsModule$interventions

#collapse the above lists into one string per row, separated by ;
conditions_collapsed <- sapply(conditions, function(v) paste(v, collapse = "; "))
phases_collapsed <- sapply(phases, function(v) paste(v, collapse = "; "))
keywords_collapsed <- sapply(keywords, function(v) paste(v, collapse = "; "))
interventions_collapsed <- sapply(interventions, function(v) paste(v, collapse = "; "))


drug_names <- sapply(data$studies$protocolSection$armsInterventionsModule$interventions, function(df) {
  paste(df$name, collapse = "; ")
})


#combine into one big data frame for further analysis and plotting

df <- data.frame(title = data$studies$protocolSection$identificationModule$briefTitle,
                 drug_names = drug_names,
                 interventions = interventions_collapsed,
                 conditions = conditions_collapsed,
                 keywords = keywords_collapsed,
                 status = data$studies$protocolSection$statusModule$overallStatus,
                 NCT_ID = data$studies$protocolSection$identificationModule$nctId,
                 phase = phases_collapsed,
                 organization = data$studies$protocolSection$identificationModule$organization$fullName,
                 sponsor = data$studies$protocolSection$sponsorCollaboratorsModule$leadSponsor$name,
                 start_date = data$studies$protocolSection$statusModule$startDateStruct$date,
                 brief_summary = data$studies$protocolSection$descriptionModule$briefSummary) %>%
  mutate(start_year = as.numeric(str_split_i(start_date, "-", 1)))

df_filtered <- df %>%
  filter(!if_any(everything(), ~ grepl("MRI", ., fixed = TRUE)) |
         if_any(everything(), ~ grepl("Antibody", ., fixed = TRUE))) %>%
  filter(!if_any(everything(), ~ grepl("dendritic", ., ignore.case = TRUE)))

dendritic_cells <- df %>%
  filter(if_any(everything(), ~ grepl("dendritic", ., ignore.case = TRUE)))


#look at all MRI related rows to make sure they're okay to filter out 
MRI <- df %>%
  filter(if_any(everything(), ~ grepl("MRI", ., fixed = TRUE)))

MRI_antibody_check <- df %>%
  filter(if_any(everything(), ~ grepl("MRI", ., fixed = TRUE)) |
           if_any(everything(), ~ grepl("Antibody", ., fixed = TRUE))) 



#make sure there are no blank brief summaries that could be messing up the filtering or collapsing
sum(is.na(df$brief_summary))


write_csv(df_filtered, "02_collapsed_data.csv")
