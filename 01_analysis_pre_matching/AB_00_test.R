# R script to perform pre-processing of EOI data before eligibility checks  
# Author: Ankit Beniwal (ankit.beniwal@flinders.edu.au)
# Created: 26-11-2026
# Last modified: 04-12-2026

# Function to load or install packages
load_or_install <- function(packages) {
  for (package in packages) {
    if (!require(package, character.only = TRUE)) {
      install.packages(package, dependencies = TRUE)
      library(package, character.only = TRUE)
    }
  }
}

# Required packages 
packages <- c("here", "tidyverse", "writexl")

# Load or install the packages
load_or_install(packages)

source(here("..", "functions", "read_qualtrics.R"))
source(here("..", "functions", "meta_rename.R"))
source(here("..", "functions", "eoi_preprocessing.R"))

# Load and process EoIs for mentor and mentee data
df_tor <- eoi_preprocess(here::here("00_data", "raw_data", "eoi_mentor.csv"),
                         here::here("00_data", "raw_data", "metadata_eoi_mentor.csv"))

df_tee <- eoi_preprocess(here::here("00_data", "raw_data", "eoi_mentee.csv"),
                         here::here("00_data", "raw_data", "metadata_eoi_mentee.csv"))

# Check for duplicates and hard-code any other information

# Standardize "60%" and "0.8FTE" specifically in parttime_FTE column
# Fix college for mentee_50 (incorrect college in data)
# df_tee <- df_tee %>%
#   mutate(parttime_FTE = if_else(parttime_FTE == "60%", "0.6", parttime_FTE), 
#          parttime_FTE = if_else(parttime_FTE == "0.8FTE", "0.8", parttime_FTE),
#          college = if_else(id == "mentee_50", "Education, Psychology and Social Work", college))

# Combine the mentor and mentee tibbles into one
full_df <- full_join(df_tor, df_tee)

df_by_college <- full_df %>% 
  select(college, role, name, email)

# Writing to an xlsx file for quick analysis
write_xlsx(
  df_by_college,
  # here::here("00_data", "processed_data", "applicants_by_college_with_email_25.xlsx"),
  here::here("01_analysis_pre_matching", "test.xlsx"))

# Writing to new csv files for further analysis
# write.csv(df_tor, here::here("01_analysis_pre_matching", "eoi_mentor_preprocessed.csv"), row.names = FALSE)
# write.csv(df_tee, here::here("01_analysis_pre_matching", "eoi_mentee_preprocessed.csv"), row.names = FALSE)
# write.csv(full_df, here::here("01_analysis_pre_matching", "eoi_combined_preprocessed.csv"), row.names = FALSE)