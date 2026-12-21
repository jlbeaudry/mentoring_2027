#title: "Researcher Mentoring Program for Early-Career Researchers (2027)"
# subtitle: "Data Script for Preprocessing the EOIs"
#author: "Jen Beaudry"
#date: "December 2026"

# Uing R script to perform pre-processing of EOI data before eligibility checks  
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

# load functions
source(here("..", "functions", "read_qualtrics.R"))
source(here("..", "functions", "meta_rename.R"))
source(here("..", "functions", "eoi_preprocessing.R"))
source(here("..", "functions", "missing_data.R"))


# Load and process EoIs for mentor and mentee data
df_tor <- eoi_preprocess(here::here("00_data", "raw_data", "eoi_mentor.csv"),
                         here::here("00_data", "raw_data", "metadata_eoi_mentor.csv"))

df_tee <- eoi_preprocess(here::here("00_data", "raw_data", "eoi_mentee.csv"),
                         here::here("00_data", "raw_data", "metadata_eoi_mentee.csv"))


#### CHECK FOR DUPLICATES ####

# [note: the reason this is here is so I can use the data for reporting]

# get our starting numbers

original_n_tee <- nrow(df_tee)
original_n_tor <- nrow(df_tor)

# we then need to create values for 'dup_tee' & 'dup_tor' that we can use in the
# report, if there are any duplicates. Don't need if there are no duplicates.

# MENTORS

# check for duplicates in the data
# integer(0) means there are no duplicates
# any other number reflects a duplicate. Two or more numbers indicates two or
# more duplicates. 

which(duplicated(df_tor$surname))

# if no duplicate, add a duplicate variable so it matches the mentee data

# two possible duplicates flagged; 1 real duplicate

# need for the report
dup_tor <- "1"

# mark the duplicates in the data; if none, add a duplicate column so it matches the 
# mentee data and the rest of the code

df_tor <- df_tor %>%
  mutate (duplicate = ifelse ((id %in% "mentor_50"),
                              "yes",
                              "no"))

 df_tor <- df_tor %>%
   filter (duplicate %in% "no")


# double check by looking at first name duplicates before moving forward
which(duplicated(df_tor$first_name))

# six people share the same first names (three pairs); no duplicates


# MENTEES 

which(duplicated(df_tee$surname))

# 0 real duplicates

# after reviewing the raw data, indicate duplicates in the df

# df_tee <- df_tee %>%
#   mutate (duplicate = ifelse ((id %in% "mentee_39")|
#                                 (id %in% "mentee_38")|
#                                 (id %in% "mentee_17"),
#                               "yes",
#                               "no"
#   )) 

df_tee <- df_tee %>%
  mutate (duplicate = "no")



# four people share the same first names (two pairs); no duplicates

# double check by looking at first name duplicates before moving forward. 1 shared name. 
which(duplicated(df_tee$first_name))

dup_tee <- "0"

# let's rename the bridge mentor value with simpler text (remove the 'Yes, as a ...")

df_tor <- df_tor %>%
  mutate(
    tiered = case_when(
      str_detect(tiered, "Bridge Mentor") ~ "Bridge Mentor",
      str_detect(tiered, "Lead Mentor") ~ "Lead Mentor",
      tiered == "No" ~ "Regular Mentor",
      TRUE ~ tiered
    )
  ) 


#### COMBINE & WRITE NEW FILES ####

# we use the full_df later, but not in the 01_.Rmd file

full_df <- full_join(df_tor, df_tee)

# row.names gets rid of the first column from the dataframe.

write.csv(df_tor, here::here("00_data", "processed_data", "eoi_mentor_preprocessed.csv"), row.names = FALSE)

write.csv(df_tee, here::here("00_data", "processed_data", "eoi_mentee_preprocessed.csv"), row.names = FALSE)

# write.csv(full_df, here::here("00_data", "processed_data", "eoi_combined_preprocessed.csv"), row.names = FALSE)

# these files contain the ineligible folks and duplicates and incomplete applications




#### SAVE SIMPLE DATA FOR MENTORING INTEGRITY CHECK & COLLEGES ####

# remove the duplicates & combine the mentor and mentee tibbles into one

df <- full_df |> 
  filter(duplicate == "no")

# I need to check with the Colleges before I go ahead with the matching process.
# row.names gets rid of the first column from the dataframe.

df_with_college <- df %>% 
  select(c(college, role, name, email))

# we also need the names of mentors, so when we send out the final 
# evaluation, we can remind those who hadn't completed an eoi to do so.

# Writing to an xlsx file for quick analysis, just in case
write_xlsx(
  df_with_college,
  here::here("00_data", "processed_data", "applicants_with_college_and_email_27.xlsx"))

# remove the duplicates & create a count table with the college breakdown

df_college_summary <- df %>% 
  select(c(college, role)) |> 
  count(college, role) |> 
  pivot_wider(names_from = role, 
              values_from = n,
              values_fill = 0) |> 
  janitor::adorn_totals("row")

# we also need the names of mentors, so when we send out the final 
# evaluation, we can remind those who hadn't completed an eoi to do so.

# Writing to an xlsx file for quick analysis, just in case
write_xlsx(
  df_college_summary,
  here::here("00_data", "processed_data", "college_summary.xlsx"))

#### REMOVE DFs THAT AREN'T NEEDED FOR FURTHER ANALYSIS
  # these dfs are loaded in my 01_ Rscript

rm(
  df_college_summary,
  df_with_college,
  df,
  full_df)

