setwd("~/Desktop/ADC Market Analysis")
library(tidyverse)

df <- read_csv("02_collapsed_data.csv")




#condition frequencies, unlist all rows from the conditions column, split on ; 
#turn into table with frequency info - get an idea of what all the conditions are across all trials
all_conditions_list <- as.data.frame(table(unlist(strsplit(df$conditions, "; ")))) %>%
  arrange(desc(Freq))


#use the above table to build a look up table!! 
cancer_lookup <- tribble(
  ~keyword, ~category,
  "Breast", "Breast Cancer",
  "TNBC", "Breast Cancer",
  "Prostat", "Prostate Cancer",
  "Ovarian", "Ovarian Cancer",
  "Ovary", "Ovarian Cancer",
  "Gastric", "Gastric Cancer", 
  "Solid Tumor", "Solid Tumor",
  "Solid Tumour", "Solid Tumor",
  "Solid Malignancies", "Solid Tumor",
  "Solid Cancer", "Cancer NOS",
  "Advanced Cancer", "Cancer NOS",
  "Advanced Cancers", "Cancer NOS",
  "Metastatic Cancer", "Cancer NOS",
  "Oncology", "Cancer NOS",
  "Astrocytoma", "Brain Cancer",
  "Glioma", "Brain Cancer", 
  "GBM", "Brain Cancer",
  "Brain", "Brain Cancer",
  "Oligodendroglioma", "Brain Cancer",
  "Penile Cancer", "Penile Cancer",
  "Neoplasm", "Solid Tumor",
  "Neoplam", "Solid Tumor",
  "Endometrial", "Endometrial Cancer",
  "Bladder", "Bladder Cancer",
  "NMIBC", "Bladder Cancer",
  "Colorectal", "Colorectal Cancer",
  "Colo-rectal", "Colorectal Cancer",
  "mCRC", "Colorectal Cancer",
  "Pancreatic", "Pancreatic Cancer",
  "Cervical", "Cervical Cancer",
  "Cervix", "Cervical Cancer",
  "Melanoma", "Melanoma",
  "Urothelial", "Urothelial Cancer",
  "Lung", "Lung Cancer",
  "Head and Neck", "Head and Neck Cancer",
  "Head and/or Neck", "Head and Neck Cancer",
  "Fallopian", "Fallopian Tube Cancer",
  "Glioblastoma", "Glioblastoma",
  "NSCLC", "Lung Cancer",
  "Lymphoma", "Lymphoma",
  "Esophageal", "Esophageal Cancer",
  "Esophagus", "Esophageal Cancer",
  "Peritoneal", "Peritoneal Cancer",
  "Leukemia", "Leukemia",
  "LEUKEMIA", "Leukemia",
  "Biliary", "Biliary Tract Cancer",
  "Renal", "Kidney Cancer",
  "Myeloma", "Multiple Myeloma",
  "Kidney", "Kidney Cancer",
  "Cholangiocarcinoma", "Cholangiocarcinoma",
  "Osteosarcoma", "Osteosarcoma",
  "Nasopharyngeal", "Nasopharyngeal Cancer",
  "Mesothelioma", "Mesothelioma", 
  "Neuroendocrine", "Neuroendocrine Cancer",
  "Ewing's", "Ewing's Sarcoma",
  "Rhabdomyosarcoma", "Rhabdomyosarcoma",
  "Hematopoietic", "Hematopoietic Cancer",
  "Digestive Cancer", "Digestive Cancer",
  "Adenocarcinoma", "Adenocarcinoma",
  "Adenoid Cystic Carcinoma", "Adenoid Cystic Carcinoma", 
  "Sinonasal Carcinoma", "Sinonasal Carcinoma",
  "Soft Tissue Sarcoma", "Soft Tissue Sarcoma",
  "Hepatocellular", "Liver Cancer",
  "Salivary Gland", "Salivary Gland Carcinoma",
  "Epithelial Tumor", "Epithelial Tumor",
  "Central Nervous System Tumor", "Central Nervous System Tumor",
  "Urothelium", "Urothelial Cancer",
  "CSCC", "Squamous Cell Carcinoma",
  "Liver Cancer", "Liver Cancer",
  "Undifferentiated Pleomorphic Sarcoma", "Pleomorphic Sarcoma",
  "Myxofibrosarcoma", "Myxofibrosarcoma",
  "Gynecological", "Gynecological Tumors",
  "Advanced Hematologic Malignancies", "Hematologic Cancer"
)


#write a function that checks a string against the look-up table
categorize_condition <- function(condition_string, lookup) {
  for (i in seq_len(nrow(lookup))) {
    if (str_detect(condition_string, lookup$keyword[i])) {
      return(lookup$category[i])
    }
  }
  return("Other")
}

#apply that first function on a string split by ; (what the condition column is in the df)
categorize_all_conditions <- function(condition_string, lookup) {
  pieces <- str_split(condition_string, "; ")[[1]]
  categories <- sapply(pieces, categorize_condition, lookup = lookup)
  unique_categories <- unique(categories)
  paste(unique_categories, collapse = "; ")
}

#test
#categorize_all_conditions(df$conditions[5], cancer_lookup)


#apply the lookup function to the conditions
df <- df %>%
  mutate(categorized_condition = sapply(conditions, categorize_all_conditions, lookup = cancer_lookup))


#which conditions are still being labeled other? 
other_conditions <- df %>%
  filter(categorized_condition == "Other")

#went through manually to confirm "others" are not relevant - now filter to remove them
df_cancer_only <- df %>%
  filter(! categorized_condition == "Other")

write_csv(df_cancer_only, "df_categorized_filtered.csv")
