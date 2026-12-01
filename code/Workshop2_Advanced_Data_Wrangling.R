# ==============================================================================
# MB5370 - TECHNIQUES IN MARINE SCIENCE 1
# MODULE: R FOR MARINE SCIENCE
#
# WORKSHOP 2 - ADVANCED DATA WRANGLING:
# EXTRACTING ECOLOGICAL SIGNALS FROM NOISY SYSTEMS
#
# Author: Christo Potteparambil Nijo
#
# Workshop objectives:
# - Understand the principles of tidy data
# - Reshape datasets using pivoting functions
# - Separate and unite data columns
# - Standardise text strings and date-time formats
# - Combine biological datasets with associated metadata
# - Extract meaningful ecological signals from complex datasets
#
# ==============================================================================


# ==============================================================================
# SECTION 2.1 - WORKSHOP OVERVIEW
# ==============================================================================

# This workshop builds on foundational data wrangling skills
# developed during Workshop 1 and introduces advanced techniques
# for restructuring and combining ecological datasets.


# ==============================================================================
# SECTION 2.2 - TIDYING DATA
# ==============================================================================

# Load the tidyverse package

library(tidyverse)
# ------------------------------------------------------------------------------
# 2.2.1 - EXAMINING DIFFERENT DATA STRUCTURES
# ------------------------------------------------------------------------------

# Display the first dataset.
# Each variable occupies its own column and each observation
# occupies its own row. This represents a tidy dataset.

table1


# Display the second dataset.
# Cases and population are stored as values in the type column,
# with their corresponding numerical values in the count column.

table2


# Display the third dataset.
# Cases and population are combined within a single rate column,
# meaning that one column contains two variables.

table3
# ------------------------------------------------------------------------------
# 2.2.2 - COMPUTING RATE PER 10,000 INDIVIDUALS
# ------------------------------------------------------------------------------

# Calculate the number of cases per 10,000 individuals.
# The mutate() function creates a new variable called rate.

table1 %>%
  mutate(rate = cases / population * 10000)
# ------------------------------------------------------------------------------
# 2.2.3 - COMPUTING TOTAL CASES PER YEAR
# ------------------------------------------------------------------------------

# Calculate the total number of cases recorded in each year.
# The wt argument specifies that cases should be summed.

table1 %>%
  count(year, wt = cases)
# ------------------------------------------------------------------------------
# 2.2.4 - VISUALISING CHANGES OVER TIME
# ------------------------------------------------------------------------------

# Generate a plot showing changes in the number of cases
# recorded for each country over time.
#
# geom_line() connects observations belonging to the same country.
# geom_point() displays observations using country-specific colours.

ggplot(table1, aes(year, cases)) +
  geom_line(aes(group = country), colour = "grey50") +
  geom_point(aes(colour = country))
# ==============================================================================
# END OF SECTION 2.2 - TIDYING DATA
# ==============================================================================
# ==============================================================================
# SECTION 2.3 - PIVOTING DATA TO MAKE IT TIDY
# ==============================================================================

# Two common problems with untidy datasets:
#
# 1. One variable is spread across multiple columns.
# 2. One observation is scattered across multiple rows.
#
# The tidyr package provides two functions to address these problems:
#
# pivot_longer():
# Increases the number of rows and decreases the number of columns.
#
# pivot_wider():
# Increases the number of columns and decreases the number of rows.


# ==============================================================================
# END OF SECTION 2.3 - PIVOTING DATA TO MAKE IT TIDY
# ==============================================================================
# ==============================================================================
# SECTION 2.4 - LENGTHENING DATASETS
# ==============================================================================

# The pivot_longer() function transforms wide-format data
# into long-format data.
#
# Key arguments:
#
# cols      - Specifies the columns to pivot.
# names_to  - Names the column containing the original column names.
# values_to - Names the column containing the original cell values.
# ------------------------------------------------------------------------------
# 2.4.1 - EXPLORING THE BILLBOARD DATASET
# ------------------------------------------------------------------------------

# The billboard dataset contains weekly rankings of songs
# recorded during the year 2000.
#
# Each row represents a song, while columns wk1 to wk76
# contain its weekly chart rankings.

billboard
# ------------------------------------------------------------------------------
# 2.4.2 - TRANSFORMING WIDE DATA INTO LONG FORMAT
# ------------------------------------------------------------------------------

# Reshape the weekly ranking columns into two new variables.
#
# cols: Selects all columns beginning with "wk".
# names_to: Stores the original column names in "week".
# values_to: Stores the corresponding rankings in "rank".

billboard |>
  pivot_longer(
    cols = starts_with("wk"),
    names_to = "week",
    values_to = "rank"
  )
# ------------------------------------------------------------------------------
# 2.4.3 - REMOVING MISSING VALUES DURING PIVOTING
# ------------------------------------------------------------------------------

# Missing rankings occur when songs are no longer on the chart.
#
# The values_drop_na argument removes rows containing missing
# ranking values during the reshaping process.

billboard |>
  pivot_longer(
    cols = starts_with("wk"),
    names_to = "week",
    values_to = "rank",
    values_drop_na = TRUE
  )
# ------------------------------------------------------------------------------
# 2.4.4 - CREATING A BLOOD PRESSURE EXAMPLE DATASET
# ------------------------------------------------------------------------------

# The tribble() function allows small tibbles to be created manually.
#
# This dataset contains three individuals and two blood
# pressure measurements for each individual.

df <- tribble(
  ~id, ~bp1, ~bp2,
  "A", 100, 120,
  "B", 140, 115,
  "C", 120, 125
)
# ------------------------------------------------------------------------------
# 2.4.5 - RESHAPING BLOOD PRESSURE MEASUREMENTS
# ------------------------------------------------------------------------------

# Convert the two blood pressure measurement columns
# into a long-format dataset.
#
# Each row will represent an individual measurement.
# The original individual IDs are repeated as required.

df |>
  pivot_longer(
    cols = bp1:bp2,
    names_to = "measurement",
    values_to = "value"
  )


# ==============================================================================
# END OF SECTION 2.4 - LENGTHENING DATASETS
# ==============================================================================
# ==============================================================================
# SECTION 2.5 - WIDENING DATASETS
# ==============================================================================

# The pivot_wider() function performs the opposite operation
# to pivot_longer().
#
# It increases the number of columns and reduces the number
# of rows when observations are spread across multiple rows.
#
# Key arguments:
#
# names_from  - Identifies the source of the new column names.
# values_from - Identifies the source of the new cell values.
# id_cols     - Identifies the variables that uniquely define each row.


# ------------------------------------------------------------------------------
# 2.5.1 - EXPLORING THE PATIENT EXPERIENCE DATASET
# ------------------------------------------------------------------------------

# Examine the original patient experience dataset.
# Each organisation may have multiple rows representing
# different survey measurements.

cms_patient_experience
# ------------------------------------------------------------------------------
# 2.5.2 - IDENTIFYING DISTINCT MEASUREMENT CATEGORIES
# ------------------------------------------------------------------------------

# Identify the unique combinations of measurement codes
# and their corresponding measurement titles.

cms_patient_experience |>
  distinct(measure_cd, measure_title)
# ------------------------------------------------------------------------------
# 2.5.3 - INITIAL WIDENING OF THE DATASET
# ------------------------------------------------------------------------------

# Convert measurement codes into individual columns.
# Populate the new columns with patient experience scores.

cms_patient_experience |>
  pivot_wider(
    names_from = measure_cd,
    values_from = prf_rate
  )
# ------------------------------------------------------------------------------
# 2.5.4 - WIDENING USING UNIQUE IDENTIFIERS
# ------------------------------------------------------------------------------

# Specify organisation-related columns as unique identifiers.
#
# This allows measurements belonging to the same organisation
# to be combined into a single row.

cms_patient_experience |>
  pivot_wider(
    id_cols = starts_with("org"),
    names_from = measure_cd,
    values_from = prf_rate
  )
# ------------------------------------------------------------------------------
# 2.5.5 - CREATING A BLOOD PRESSURE EXAMPLE DATASET
# ------------------------------------------------------------------------------

# Create a small dataset containing blood pressure measurements
# from two patients.
#
# Patient A has three measurements, while patient B has two.

df <- tribble(
  ~id, ~measurement, ~value,
  "A", "bp1", 100,
  "B", "bp1", 140,
  "B", "bp2", 115,
  "A", "bp2", 120,
  "A", "bp3", 105
)
# ------------------------------------------------------------------------------
# 2.5.6 - WIDENING BLOOD PRESSURE MEASUREMENTS
# ------------------------------------------------------------------------------

# Convert individual measurement categories into columns.
# Each patient will now be represented by a single row.

df |>
  pivot_wider(
    names_from = measurement,
    values_from = value
  )
# ------------------------------------------------------------------------------
# 2.5.7 - IDENTIFYING NEW COLUMN NAMES
# ------------------------------------------------------------------------------

# Extract the unique measurement names that will become
# column headings in the widened dataset.

df |>
  distinct(measurement) |>
  pull()
# ------------------------------------------------------------------------------
# 2.5.8 - IDENTIFYING UNIQUE ROWS
# ------------------------------------------------------------------------------

# Remove the measurement and value columns.
# Identify the unique patient IDs that determine the rows
# of the widened dataset.

df |>
  select(-measurement, -value) |>
  distinct()
# ------------------------------------------------------------------------------
# 2.5.9 - UNDERSTANDING THE INTERNAL WIDENING PROCESS
# ------------------------------------------------------------------------------

# Demonstrate how an empty data structure can be constructed
# before measurement values are populated.
#
# The new columns initially contain missing values.

df |>
  select(-measurement, -value) |>
  distinct() |>
  mutate(x = NA, y = NA, z = NA)


# ==============================================================================
# END OF SECTION 2.5 - WIDENING DATASETS
# ==============================================================================
# ==============================================================================
# SECTION 2.6 - PIVOTING EXERCISES USING PALMER PENGUINS
# ==============================================================================

# This section applies data reshaping techniques to biological
# measurements from the Palmer Penguins dataset.
#
# Lengthening data allows multiple morphological measurements
# to be visualised together.
#
# Widening data allows biological summary statistics to be
# presented in a clear matrix format.


# ------------------------------------------------------------------------------
# 2.6.1 - LOADING THE PALMER PENGUINS PACKAGE
# ------------------------------------------------------------------------------

library(palmerpenguins)
# ------------------------------------------------------------------------------
# 2.6.2 - LENGTHENING DATA WITH PIVOT_LONGER()
# ------------------------------------------------------------------------------

# Reshape the four morphological measurement columns
# into a long-format dataset.
#
# measurement_type stores the original measurement names.
# value stores the corresponding numerical measurements.

penguins_long <- penguins |>
  pivot_longer(
    cols = c(bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g),
    names_to = "measurement_type",
    values_to = "value"
  )

# View the first six rows of the reshaped dataset.

head(penguins_long)
# ------------------------------------------------------------------------------
# 2.6.3 - VISUALISING MORPHOMETRIC DISTRIBUTIONS
# ------------------------------------------------------------------------------

# Remove missing measurement values before plotting.
#
# Generate histograms showing the distribution of each
# morphological measurement across penguin species.
#
# facet_wrap() creates a separate panel for each measurement.
# scales = "free_x" allows different measurement scales.

penguins_long |>
  drop_na(value) |>
  ggplot(aes(x = value, fill = species)) +
  geom_histogram(bins = 30, alpha = 0.7, colour = "black") +
  facet_wrap(~ measurement_type, scales = "free_x") +
  theme_minimal() +
  labs(
    title = "Morphometric distributions across penguin species",
    x = "Measurement value",
    y = "Frequency"
  )
# ------------------------------------------------------------------------------
# 2.6.4 - CALCULATING MEAN BODY MASS BY SPECIES AND ISLAND
# ------------------------------------------------------------------------------

# Remove observations with missing body mass measurements.
#
# Group the remaining observations by species and island.
# Calculate the mean body mass for each group.

mass_summary <- penguins |>
  drop_na(body_mass_g) |>
  group_by(species, island) |>
  summarise(mean_mass = mean(body_mass_g))

# View the summary table.

head(mass_summary)
# ------------------------------------------------------------
# 2.6.5 - WIDENING THE BODY MASS SUMMARY
# ------------------------------------------------------------

# Reshape the summary table from long format to wide format.

# Each row represents a penguin species, while each island
# becomes a separate column containing the mean body mass.

mass_matrix <- mass_summary |>
  pivot_wider(
    names_from = island,
    values_from = mean_mass
  )

# Display the widened summary table.

head(mass_matrix)

# ============================================================
# END OF SECTION 2.6
# ============================================================
# ======================================================================
# SECTION 2.7 - SEPARATING AND UNITING DATA TABLES
# ======================================================================

# This section demonstrates how to separate columns containing
# multiple variables and combine separate columns into one variable.


# ----------------------------------------------------------------------
# 2.7.1 - EXAMINING THE ORIGINAL DATASET
# ----------------------------------------------------------------------

# Display table3.
# The rate column contains both cases and population values,
# separated by a forward slash.

table3


# ----------------------------------------------------------------------
# 2.7.2 - SEPARATING A COLUMN INTO MULTIPLE VARIABLES
# ----------------------------------------------------------------------

# Split the rate column into two separate columns:
# cases and population.
#
# By default, separate() splits values at non-alphanumeric
# characters.

table3 %>%
  separate(rate, into = c("cases", "population"))


# ----------------------------------------------------------------------
# 2.7.3 - SPECIFYING A SEPARATOR
# ----------------------------------------------------------------------

# Explicitly specify the forward slash as the separator.
# This provides greater control over how the column is divided.

table3 %>%
  separate(rate, into = c("cases", "population"), sep = "/")


# ----------------------------------------------------------------------
# 2.7.4 - CONVERTING SEPARATED VARIABLES TO NUMERIC TYPES
# ----------------------------------------------------------------------

# By default, the separated columns contain character values.
#
# The convert = TRUE argument automatically converts the
# separated values into appropriate data types.

table3 %>%
  separate(rate, into = c("cases", "population"), convert = TRUE)


# ----------------------------------------------------------------------
# 2.7.5 - SEPARATING VALUES USING CHARACTER POSITIONS
# ----------------------------------------------------------------------

# Separate the year column into century and year.
#
# The sep = 2 argument splits the value after the first
# two characters.

table3 %>%
  separate(year, into = c("century", "year"), sep = 2)


# ----------------------------------------------------------------------
# 2.7.6 - COMBINING COLUMNS USING UNITE()
# ----------------------------------------------------------------------

# The unite() function performs the reverse operation
# of separate().
#
# Combine the century and year columns into a new column.
#
# The sep = "" argument prevents an underscore or other
# separator from appearing between the combined values.

table5 %>%
  unite(new, century, year, sep = "")


# ======================================================================
# END OF SECTION 2.7 - SEPARATING AND UNITING DATA TABLES
# ======================================================================
# ======================================================================
# SECTION 2.8 - WRANGLING STRINGS AND DATES
# ======================================================================

# This section introduces techniques for standardising text strings
# and converting dates and timestamps into appropriate data types.
#
# These techniques are particularly important when combining marine
# datasets collected from different instruments and field surveys.


# ----------------------------------------------------------------------
# 2.8.1 - STANDARDISING TEXT WITH STRINGR
# ----------------------------------------------------------------------

# Load the tidyverse package.

library(tidyverse)

# Create a messy dataset containing inconsistent field site names.
#
# The site names contain differences in capitalisation,
# whitespace and the use of underscores.

messy_sites <- tibble(
  site_id = c(" Nelly Bay", "nelly_bay", "NELLY BAY",
              " Geoffrey_Bay ", "geoffrey bay")
)

# Use stringr functions within mutate() to standardise the text.

clean_sites <- messy_sites |>
  mutate(
    # 1. Convert everything to lowercase
    site_clean = str_to_lower(site_id),
    
    # 2. Replace any spaces with underscores
    site_clean = str_replace_all(site_clean, pattern = " ",
                                 replacement = "_"),
    
    # 3. Trim any leading or trailing whitespace
    site_clean = str_trim(site_clean)
  )

# Display the original and processed site names.

print(clean_sites)


# ----------------------------------------------------------------------
# 2.8.2 - MASTERING TIME WITH LUBRIDATE
# ----------------------------------------------------------------------

# Load the lubridate package.

library(lubridate)

# Parse dates recorded using different formatting conventions.
#
# dmy() interprets dates in day-month-year order.
# ymd() interprets dates in year-month-day order.

date_1 <- dmy("25/12/2026")
date_2 <- ymd("2026-12-25")

# Check whether R recognises these as identical Date objects.

date_1 == date_2


# ----------------------------------------------------------------------
# 2.8.3 - PROCESSING MARINE SENSOR TIMESTAMPS
# ----------------------------------------------------------------------

# Create a tibble containing raw sensor timestamps
# and associated temperature measurements.

sensor_data <- tibble(
  raw_time = c("14-05-2026 08:30:00",
               "14-05-2026 08:45:00",
               "14-05-2026 09:00:00"),
  temperature = c(24.5, 24.6, 24.4)
)

# Convert character timestamps into POSIXct datetime objects.
#
# dmy_hms() interprets day, month, year, hours,
# minutes and seconds.

sensor_clean <- sensor_data |>
  mutate(
    true_time = dmy_hms(raw_time)
  )

# Display the processed sensor dataset.

print(sensor_clean)


# ======================================================================
# END OF SECTION 2.8 - WRANGLING STRINGS AND DATES
# ======================================================================
# =====================================================================
# SECTION 2.9 - RELATIONAL DATA: JOINING TABLES
# =====================================================================

# Relational data architecture allows information to be stored
# across multiple tables to reduce redundancy.
#
# Biological observations can be combined with spatial metadata
# using a common identifying column known as a key.
#
# In this example, site_code is the common key.


# ---------------------------------------------------------------------
# 2.9.1 - CREATING BIOLOGICAL OBSERVATION DATA
# ---------------------------------------------------------------------

# Create a tibble containing fish species observations,
# sampling site codes and abundance counts.

observations <- tibble(
  site_code = c("NB", "GB", "MI", "NB", "HB"),
  species = c("Trout", "Snapper", "Trout", "Cod", "Trout"),
  count = c(5, 2, 1, 3, 8)
)


# ---------------------------------------------------------------------
# 2.9.2 - CREATING SPATIAL METADATA
# ---------------------------------------------------------------------

# Create a separate metadata table containing sampling site codes,
# marine management zones and latitude coordinates.

site_metadata <- tibble(
  site_code = c("NB", "GB", "MI", "RP", "WP"),
  zone = c("Marine National Park", "Conservation Park",
           "Habitat Protection", "General Use", "Other Use"),
  lat = c(-19.16, -19.15, -19.14, -19.12, -19.11)
)


# ---------------------------------------------------------------------
# 2.9.3 - COMBINING TABLES USING LEFT_JOIN()
# ---------------------------------------------------------------------

# Retain all biological observations from the left table.
#
# Attach spatial metadata wherever the site codes match.
# Unmatched observations receive NA values for the metadata.

joined_data <- observations |>
  left_join(site_metadata, by = join_by(site_code))

print(joined_data)


# ---------------------------------------------------------------------
# 2.9.4 - RETAINING MATCHING OBSERVATIONS USING INNER_JOIN()
# ---------------------------------------------------------------------

# Retain only observations with matching site codes
# in both the biological and spatial metadata tables.
#
# Observations without corresponding spatial metadata
# are excluded from the resulting dataset.

matched_data <- observations |>
  inner_join(site_metadata, by = join_by(site_code))

glimpse(matched_data)


# ---------------------------------------------------------------------
# 2.9.5 - IDENTIFYING UNMATCHED OBSERVATIONS USING ANTI_JOIN()
# ---------------------------------------------------------------------

# Identify biological observations that do not have
# corresponding records in the spatial metadata table.
#
# This provides a diagnostic method for identifying
# missing metadata or inconsistent sampling site codes.

missing_context <- observations |>
  anti_join(site_metadata, by = join_by(site_code))
# =====================================================================
# END OF SECTION 2.9 - RELATIONAL DATA: JOINING TABLES
# =====================================================================
# =====================================================================
# SECTION 2.10 - HANDLING MISSING VALUES
# =====================================================================

# Missing values are common in marine science datasets due to
# equipment failures, incomplete observations and sampling limitations.
#
# Appropriate handling of missing values is essential for reliable
# statistical analysis and ecological interpretation.


# ---------------------------------------------------------------------
# 2.10.1 - CONVERTING LEGACY ERRORS WITH NA_IF()
# ---------------------------------------------------------------------

# Older oceanographic instruments may record invalid measurements
# using numerical error codes such as -99 or -999.
#
# These values must be converted into genuine NA values before
# calculating statistical summaries.


# Raw data from an old temperature logger

logger_data <- tibble(
  depth_m = c(10, 20, 30, 40),
  temp_c = c(24.5, 24.1, -999, 23.5)
)


# Convert the -999 error codes to true NA values

fixed_logger <- logger_data |>
  mutate(temp_c = na_if(temp_c, -999))


# Display the corrected temperature dataset.

print(fixed_logger)


# ---------------------------------------------------------------------
# 2.10.2 - REPLACING MISSING VALUES WITH COALESCE()
# ---------------------------------------------------------------------

# In some ecological datasets, missing values represent known
# zero observations rather than unavailable measurements.
#
# The coalesce() function replaces missing values with the first
# available non-missing value.


# Simulate some count data

shark_counts <- tibble(
  site = c("Reef_A", "Reef_B", "Reef_C"),
  shark_count = c(3, NA, 5)
)


# Replace NA with 0

shark_fixed <- shark_counts |>
  mutate(shark_count = coalesce(shark_count, 0))


# Display the corrected shark abundance dataset.

print(shark_fixed)


# ---------------------------------------------------------------------
# 2.10.3 - THE SPECIAL CASE OF NAN (NOT A NUMBER)
# ---------------------------------------------------------------------

# NA represents an unavailable or unknown value.
#
# NaN represents an undefined mathematical result, such as
# dividing zero by zero.
#
# This example demonstrates how NaN can occur when calculating
# Catch Per Unit Effort (CPUE).


cpue_data <- tibble(
  site = c("Bay_1", "Bay_2"),
  catch = c(10, 0),
  effort_hours = c(2, 0)
)


# Calculating CPUE (catch / effort)

cpue_calc <- cpue_data |>
  mutate(
    cpue = catch / effort_hours
  )


# Display the calculated CPUE values.

print(cpue_calc)


# ---------------------------------------------------------------------
# 2.10.4 - IMPLICIT MISSING VALUES AND THE ZERO-DATA FRAMEWORK
# ---------------------------------------------------------------------

# Ecological catch records may only contain observations where
# a species was successfully caught.
#
# The absence of a record may represent a zero catch at a
# surveyed location.
#
# The complete() function creates missing combinations of
# sampling sites and species.


# Create the raw coral trout catch dataset.

raw_catch <- tibble(
  site = c("Reef_1", "Reef_1", "Reef_2"),
  species = c("Pmaculatus", "Pleopardus", "Pmaculatus"),
  count = c(5, 2, 8)
)


# Force inclusion of hidden zero-catch data

full_catch_matrix <- raw_catch |>
  complete(site, species, fill = list(count = 0))


# Display the completed ecological catch matrix.

print(full_catch_matrix)


# ---------------------------------------------------------------------
# 2.10.5 - REMOVING MISSING VALUES USING DROP_NA()
# ---------------------------------------------------------------------

# Missing measurements caused by instrument failure may need
# to be excluded from subsequent statistical analyses.
#
# The drop_na() function removes rows containing missing
# values in the specified column.


# Create an example salinity sensor dataset.

sensor_log <- tibble(
  day = 1:4,
  salinity = c(35.2, 35.1, NA, 35.3)
)


# Remove any row where salinity is missing

clean_log <- sensor_log |>
  drop_na(salinity)


# =====================================================================
# END OF SECTION 2.10 - HANDLING MISSING VALUES
# =====================================================================
# ============================================================
# SECTION 2.11 - PRACTICAL EXERCISES:
# PENGUINS, PIVOTS, AND JOINING DATA
# ============================================================

# ------------------------------------------------------------
# 2.11.1 - CLEANING THE MESSY METADATA
# ------------------------------------------------------------

# Make sure the required packages are loaded.

library(tidyverse)
library(palmerpenguins)

# The messy metadata provided by your colleague.

island_metadata <- tibble(
  island_name = c(" biscoe", "Dream ", "Torgersen"),
  station_install = c("15/01/2003", "22-03-2004", "05/11/2001"),
  latitude = c(-64.81, -64.73, -64.76)
)

# Display the original metadata table.

print(island_metadata)
# Remove unnecessary whitespace from island names.
# Standardise capitalisation to match the penguins dataset.
# Convert station installation dates into Date objects.

clean_metadata <- island_metadata |>
  mutate(
    island_name = str_trim(island_name),
    island_name = str_to_title(island_name),
    station_install = dmy(station_install)
  )

# Display the cleaned metadata.

print(clean_metadata)
# ------------------------------------------------------------
# 2.11.2 - THE RELATIONAL JOIN
# ------------------------------------------------------------

# Combine the biological penguin observations with the
# cleaned spatial metadata.

# Match the island column in penguins with the
# island_name column in clean_metadata.

penguins_spatial <- penguins |>
  left_join(
    clean_metadata,
    by = join_by(island == island_name)
  )

# Scroll to the right to see the new columns.

head(penguins_spatial)
# ------------------------------------------------------------
# 2.11.3 - THE WIDE SUMMARY MATRIX
# ------------------------------------------------------------

# Remove observations with missing body mass measurements.
# Group observations by species and island.
# Calculate the maximum recorded body mass for each group.

max_mass_summary <- penguins_spatial |>
  drop_na(body_mass_g) |>
  group_by(species, island) |>
  summarise(max_mass = max(body_mass_g))

# Reshape the summary into a wide-format matrix.
# Each row represents a penguin species.
# Each island becomes a separate column.

max_mass_matrix <- max_mass_summary |>
  pivot_wider(
    names_from = island,
    values_from = max_mass
  )

# Display the final wide summary matrix.

print(max_mass_matrix)


# ============================================================
# END OF SECTION 2.11 - PRACTICAL EXERCISES
# ============================================================
# ============================================================
# SECTION 2.12 - KEYSTONE EXERCISE
# ESTUARY FISH SURVEY - DATA RESCUE MISSION
# ============================================================

# Investigate the relationship between water quality and
# predatory fish assemblages along the Ross River Estuary.

# ============================================================
# PHASE 1 - INGESTION AND DECONTAMINATION
# ============================================================

# ------------------------------------------------------------
# 2.12.1 - LOADING REQUIRED PACKAGES
# ------------------------------------------------------------

library(tidyverse)
library(readxl)
library(lubridate)

# ------------------------------------------------------------
# 2.12.2 - IMPORTING THE FOUR ESTUARY DATASETS
# ------------------------------------------------------------

# Specify the location of the Excel catch log.

catch_file <- "data/workshop2/estuary_catch_log.xlsx"

# Identify all spreadsheet tabs within the Excel workbook.

catch_sheets <- excel_sheets(catch_file)

print(catch_sheets)

# AI-assisted code:
# Prompt: How can I import all Excel tabs from the estuary
# catch log and combine them into a single tidyverse dataset?

# Read every spreadsheet tab and combine the resulting tables.

catch_raw <- map_dfr(
  catch_sheets,
  function(sheet) {
    read_excel(catch_file, sheet = sheet)
  }
)

# Import the spatial metadata.

metadata_raw <- read_csv(
  "data/workshop2/estuary_metadata.csv"
)

# Import the water quality sensor readings.

sonde_raw <- read_csv(
  "data/workshop2/estuary_sonde_data.csv"
)

# Import the taxonomic species dictionary.

dictionary_raw <- read_csv(
  "data/workshop2/species_dictionary.csv"
)

# ------------------------------------------------------------
# 2.12.3 - INSPECTING THE IMPORTED DATASETS
# ------------------------------------------------------------

# Examine column names, data types and dataset structures.

glimpse(catch_raw)

glimpse(metadata_raw)

glimpse(sonde_raw)

glimpse(dictionary_raw)
# ------------------------------------------------------------
# 2.12.4 - CLEANING THE FISH CATCH DATA
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Standardise site and species names to lowercase
# with underscores, remove unnecessary whitespace, and
# convert catch dates into Date objects using tidyverse.

catch_clean <- catch_raw |>
  mutate(
    site = str_trim(site),
    site = str_to_lower(site),
    site = str_replace_all(site, "\\s+", "_"),
    species = str_trim(species),
    species = str_to_lower(species),
    species = str_replace_all(species, "\\s+", "_"),
    date = as.Date(date)
  )

# Inspect the cleaned catch dataset.

glimpse(catch_clean)

# Display unique site and species names.

unique(catch_clean$site)

unique(catch_clean$species)


# ------------------------------------------------------------
# 2.12.5 - CLEANING THE SPATIAL METADATA
# ------------------------------------------------------------

# Standardise site names to ensure that they match
# the corresponding names in the fish catch dataset.

metadata_clean <- metadata_raw |>
  mutate(
    site_name = str_trim(site_name),
    site_name = str_to_lower(site_name),
    site_name = str_replace_all(site_name, "\\s+", "_")
  )

# Display the cleaned spatial metadata.

print(metadata_clean)


# ------------------------------------------------------------
# 2.12.6 - CLEANING THE SPECIES DICTIONARY
# ------------------------------------------------------------

# Standardise common names to match the fish catch data.
# Preserve the original scientific names.

dictionary_clean <- dictionary_raw |>
  mutate(
    common_name = str_trim(common_name),
    common_name = str_to_lower(common_name),
    common_name = str_replace_all(common_name, "\\s+", "_")
  )

# Display the cleaned taxonomic dictionary.

print(dictionary_clean)


# ------------------------------------------------------------
# 2.12.7 - CLEANING WATER QUALITY SENSOR DATA
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Standardise sensor site names, convert timestamps
# recorded in day/month/year hour:minute format into
# Date-Time objects, and replace erroneous turbidity
# readings of -999.0 with NA.

sonde_clean <- sonde_raw |>
  mutate(
    site = str_trim(site),
    site = str_to_lower(site),
    site = str_replace_all(site, "\\s+", "_"),
    timestamp = dmy_hm(timestamp),
    turbidity = na_if(turbidity, -999.0)
  )

# Examine the cleaned water quality dataset.

glimpse(sonde_clean)

head(sonde_clean)


# ------------------------------------------------------------
# 2.12.8 - VERIFYING DATA CLEANING
# ------------------------------------------------------------

# Check for remaining erroneous turbidity measurements.

sum(sonde_clean$turbidity == -999.0, na.rm = TRUE)

# Count missing turbidity measurements after cleaning.

sum(is.na(sonde_clean$turbidity))

# Check whether any timestamps failed to parse.

sum(is.na(sonde_clean$timestamp))

# Check whether any catch dates are missing.

sum(is.na(catch_clean$date))

# Compare site identifiers across the three datasets.

unique(catch_clean$site)

unique(metadata_clean$site_name)

unique(sonde_clean$site)

# Compare common species names with the taxonomic dictionary.

unique(catch_clean$species)

unique(dictionary_clean$common_name)


# ============================================================
# END OF PHASE 1 - INGESTION AND DECONTAMINATION
# ============================================================
# ============================================================
# PHASE 2 - THE RELATIONAL ARCHITECTURE
# ============================================================

# ------------------------------------------------------------
# 2.12.9 - SUMMARISING DAILY WATER QUALITY DATA
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Summarise 15-minute water quality sensor readings
# into daily mean temperature and salinity for each site
# using floor_date(), group_by() and summarise().

# Convert sensor timestamps into daily dates.
# Group observations by sampling site and date.
# Calculate daily mean temperature and salinity.
# Exclude missing measurements from the calculations.

daily_water_quality <- sonde_clean |>
  mutate(
    date = as.Date(floor_date(timestamp, unit = "day"))
  ) |>
  group_by(site, date) |>
  summarise(
    mean_temperature = mean(temperature, na.rm = TRUE),
    mean_salinity = mean(salinity, na.rm = TRUE),
    .groups = "drop"
  )

# Examine the daily water quality summary.

head(daily_water_quality)

glimpse(daily_water_quality)


# ------------------------------------------------------------
# 2.12.10 - TAXONOMIC TRANSLATION
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Join the cleaned species dictionary to the fish
# catch dataset using the standardised common species names
# and replace the common names with scientific names.

# Match the species column in catch_clean with the
# common_name column in dictionary_clean.

catch_taxonomic <- catch_clean |>
  left_join(
    dictionary_clean,
    by = join_by(species == common_name),
    relationship = "many-to-one"
  ) |>
  select(-species)

# Examine the taxonomically translated catch dataset.

head(catch_taxonomic)

glimpse(catch_taxonomic)

# Display the scientific species names.

unique(catch_taxonomic$scientific_name)


# ------------------------------------------------------------
# 2.12.11 - THE GRAND JOIN
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Combine the taxonomically translated fish catch
# data with spatial metadata and daily water quality
# summaries using left_join() and appropriate joining keys.

# First attach the spatial coordinates and estuary zones.
# Then attach daily environmental measurements by matching
# both the sampling site and sampling date.

master_data <- catch_taxonomic |>
  left_join(
    metadata_clean,
    by = join_by(site == site_name),
    relationship = "many-to-one"
  ) |>
  left_join(
    daily_water_quality,
    by = join_by(site, date),
    relationship = "many-to-one"
  )

# Examine the combined master dataset.

head(master_data)

glimpse(master_data)


# ------------------------------------------------------------
# 2.12.12 - VERIFYING THE RELATIONAL JOINS
# ------------------------------------------------------------

# Check the number of rows before and after joining.

nrow(catch_clean)

nrow(catch_taxonomic)

nrow(master_data)

# Check for unmatched scientific species names.

sum(is.na(master_data$scientific_name))

# Check for unmatched spatial metadata.

sum(is.na(master_data$zone))

sum(is.na(master_data$lat))

sum(is.na(master_data$lon))

# Check for missing daily environmental measurements.

sum(is.na(master_data$mean_temperature))

sum(is.na(master_data$mean_salinity))

# Display the unique estuary zones.

unique(master_data$zone)

# Check for repeated site-date-species combinations.
# These will need to be considered before completing
# the zero-catch framework in Phase 3.

master_data |>
  count(site, date, scientific_name) |>
  filter(n > 1)


# ============================================================
# END OF PHASE 2 - THE RELATIONAL ARCHITECTURE
# ============================================================
# ============================================================
# PHASE 3 - THE ZERO-CATCH FRAMEWORK
# ============================================================

# ------------------------------------------------------------
# 2.12.13 - CONSTRUCTING THE COMPLETE CATCH FRAMEWORK
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Create a complete site-date-species framework
# using tidyr::complete() and replace missing fish catch
# counts with zero using coalesce().

# Retain the biological observations and their identifying
# variables before completing the dataset.

# Generate all combinations of sampling sites, dates
# and scientific species names.

# Replace missing catch counts with zero.

complete_catch <- master_data |>
  select(site, date, scientific_name, count) |>
  complete(site, date, scientific_name) |>
  mutate(
    count = coalesce(count, 0)
  )

# Examine the completed catch framework.

head(complete_catch)

glimpse(complete_catch)


# ------------------------------------------------------------
# 2.12.14 - RESTORING SPATIAL AND ENVIRONMENTAL METADATA
# ------------------------------------------------------------

# The newly created zero-catch observations also require
# spatial coordinates, estuary zones and water quality data.

# Reattach the cleaned spatial metadata using the site
# identifier.

# Reattach daily environmental measurements using both
# site and sampling date as matching keys.

master_complete <- complete_catch |>
  left_join(
    metadata_clean,
    by = join_by(site == site_name),
    relationship = "many-to-one"
  ) |>
  left_join(
    daily_water_quality,
    by = join_by(site, date),
    relationship = "many-to-one"
  )

# Examine the completed master dataset.

head(master_complete)

glimpse(master_complete)


# ------------------------------------------------------------
# 2.12.15 - VERIFYING THE ZERO-CATCH FRAMEWORK
# ------------------------------------------------------------

# Compare the original and completed dataset sizes.

nrow(master_data)

nrow(master_complete)

# Calculate the number of newly created observations.

nrow(master_complete) - nrow(master_data)

# Count the number of zero-catch observations.

sum(master_complete$count == 0)

# Check for remaining missing catch values.

sum(is.na(master_complete$count))

# Verify that the total recorded fish catch has not changed.

sum(master_data$count, na.rm = TRUE)

sum(master_complete$count, na.rm = TRUE)

# Check for missing spatial and environmental metadata.

sum(is.na(master_complete$zone))

sum(is.na(master_complete$lat))

sum(is.na(master_complete$lon))

sum(is.na(master_complete$mean_temperature))

sum(is.na(master_complete$mean_salinity))

# Check the number of unique sampling sites.

n_distinct(master_complete$site)

# Check the number of unique sampling dates.

n_distinct(master_complete$date)

# Check the number of unique scientific species names.

n_distinct(master_complete$scientific_name)

# Verify the expected size of the completed framework.

n_distinct(master_complete$site) *
  n_distinct(master_complete$date) *
  n_distinct(master_complete$scientific_name)

# Check for duplicate site-date-species combinations.

master_complete |>
  count(site, date, scientific_name) |>
  filter(n > 1)


# ============================================================
# END OF PHASE 3 - THE ZERO-CATCH FRAMEWORK
# ============================================================
# ============================================================
# PHASE 4 - STATISTICAL EXTRACTION
# ============================================================

# ------------------------------------------------------------
# 2.12.16 - CALCULATING MEAN AND STANDARD ERROR
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Generate a statistical summary table showing
# the mean and standard error of fish catch and salinity
# for each scientific species across each estuary zone.

# Group observations by scientific species and estuary zone.
# Calculate the mean and standard error of fish catch
# and daily salinity measurements.
#
# Calculate salinity standard error before summarising
# mean_salinity to avoid overwriting the original variable.

fish_stats <- master_complete |>
  group_by(scientific_name, zone) |>
  summarise(
    n = n(),
    mean_catch = mean(count, na.rm = TRUE),
    se_catch = sd(count, na.rm = TRUE) /
      sqrt(sum(!is.na(count))),
    se_salinity = sd(mean_salinity, na.rm = TRUE) /
      sqrt(sum(!is.na(mean_salinity))),
    mean_salinity = mean(mean_salinity, na.rm = TRUE),
    .groups = "drop"
  ) |>
  select(
    scientific_name,
    zone,
    n,
    mean_catch,
    se_catch,
    mean_salinity,
    se_salinity
  )

# Display the statistical summary table.

print(fish_stats, n = Inf, width = Inf)

# ------------------------------------------------------------
# 2.12.17 - ORDERING THE ESTUARY ZONES
# ------------------------------------------------------------

# Arrange the estuary zones in their natural spatial order,
# from freshwater upstream locations towards marine waters.

fish_stats <- fish_stats |>
  mutate(
    zone = factor(
      zone,
      levels = c(
        "Upstream",
        "Middle",
        "Downstream",
        "Marine"
      )
    )
  ) |>
  arrange(scientific_name, zone)

# Display the spatially ordered summary table.

print(fish_stats, n = Inf, width = Inf)


# ------------------------------------------------------------
# 2.12.18 - VERIFYING THE STATISTICAL SUMMARY
# ------------------------------------------------------------

# Examine the structure of the statistical summary.

glimpse(fish_stats)

# Check the number of species-zone combinations.

nrow(fish_stats)

# Verify the sample size within each group.

unique(fish_stats$n)

# Check for missing statistical values.

sum(is.na(fish_stats$mean_catch))

sum(is.na(fish_stats$se_catch))

sum(is.na(fish_stats$mean_salinity))

sum(is.na(fish_stats$se_salinity))

# Verify the spatial ordering of the estuary zones.

levels(fish_stats$zone)


# ============================================================
# END OF PHASE 4 - STATISTICAL EXTRACTION
# ============================================================
# ============================================================
# PHASE 5 - VISUAL COMMUNICATION
# ============================================================

# ------------------------------------------------------------
# 2.12.19 - VISUALISING FISH ABUNDANCE ALONG THE
#           ESTUARY SALINITY GRADIENT
# ------------------------------------------------------------

# AI-assisted code
# Prompt: Create a professional multi-panel plot showing
# mean fish catch along the estuary salinity gradient,
# including standard error bars, spatial ordering and
# italicised scientific species names.

# Use the statistical summary generated in Phase 4.
#
# The horizontal axis represents mean salinity.
# The vertical axis represents mean daily fish catch.
#
# Vertical error bars represent the standard error of catch.
# Horizontal error bars represent the standard error of salinity.
#
# facet_wrap() creates a separate panel for each species.

fish_abundance_plot <- fish_stats |>
  ggplot(
    aes(
      x = mean_salinity,
      y = mean_catch,
      group = scientific_name
    )
  ) +
  geom_line(
    colour = "grey50",
    linewidth = 0.7
  ) +
  geom_errorbar(
    aes(
      ymin = mean_catch - se_catch,
      ymax = mean_catch + se_catch
    ),
    width = 0.5
  ) +
  geom_errorbar(
    aes(
      xmin = mean_salinity - se_salinity,
      xmax = mean_salinity + se_salinity
    ),
    orientation = "y",
    width = 0.1
  ) +
  geom_point(
    aes(colour = zone),
    size = 3
  ) +
  facet_wrap(
    ~ scientific_name,
    ncol = 2
  ) +
  labs(
    title = "Fish abundance along the estuary salinity gradient",
    subtitle = "Ross River Estuary: Mean catch and salinity ± SE",
    x = "Mean salinity",
    y = "Mean daily fish catch (individuals)",
    colour = "Estuary zone"
  ) +
  theme_minimal() +
  theme(
    strip.text = element_text(
      face = "italic",
      size = 11
    ),
    plot.title = element_text(
      face = "bold",
      size = 14
    ),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )

# Display the final multi-panel plot.

print(fish_abundance_plot)


# ============================================================
# END OF PHASE 5 - VISUAL COMMUNICATION
# ============================================================
# ============================================================
# FINAL DELIVERABLES - STATISTICAL SUMMARY AND EXPORT
# ============================================================

# AI-assisted code
# Prompt: Retain both standard deviation and standard error
# in the final statistical summary to satisfy the Workshop 2
# deliverable requirements.

# Calculate standard deviations for catch and salinity
# within each species and estuary zone.

fish_stats_final <- fish_stats |>
  mutate(
    sd_catch = se_catch * sqrt(n),
    sd_salinity = se_salinity * sqrt(n)
  )

# Display the final statistical summary.

print(fish_stats_final, n = Inf, width = Inf)
# ------------------------------------------------------------
# EXPORTING THE FINAL WORKSHOP 2 OUTPUTS
# ------------------------------------------------------------

# Create a dedicated output directory for Workshop 2.

dir.create(
  "outputs/workshop2",
  recursive = TRUE,
  showWarnings = FALSE
)

# Export the completed master dataset as a CSV file.

write_csv(
  master_complete,
  "outputs/workshop2/estuary_master_dataset.csv"
)

# Save the master dataset in RDS format.

saveRDS(
  master_complete,
  "outputs/workshop2/estuary_master_dataset.rds"
)

# Export the final statistical summary table.

write_csv(
  fish_stats_final,
  "outputs/workshop2/fish_statistical_summary.csv"
)

# Save the statistical summary in RDS format.

saveRDS(
  fish_stats_final,
  "outputs/workshop2/fish_statistical_summary.rds"
)

# Export the final multi-panel plot at high resolution.

ggsave(
  filename = "outputs/workshop2/fish_abundance_plot.png",
  plot = fish_abundance_plot,
  width = 10,
  height = 7,
  units = "in",
  dpi = 300,
  bg = "white"
)

# ============================================================
# END OF WORKSHOP 2 - ADVANCED DATA WRANGLING
# ============================================================