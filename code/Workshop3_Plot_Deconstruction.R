# ============================================================
# MB5370 - TECHNIQUES IN MARINE SCIENCE 1
# WORKSHOP 3 - PLOT DECONSTRUCTION AND RECONSTRUCTION
# ============================================================
#
# Author: Christo Potteparambil Nijo
#
# Research Topic:
# Global Trends in Fisheries and Aquaculture Production
# (1950-2022)
#
# Original Figure:
# FAO (2024). The State of World Fisheries and
# Aquaculture 2024. Figure 1.
#
# Data Source:
# FAO FishStat - Global Fisheries and Aquaculture Production
#
# Objective:
# Critically evaluate, deconstruct and reconstruct a published
# scientific visualisation using R and ggplot2.
#
# ============================================================
# ============================================================
# SECTION 1 - DATA IMPORT
# ============================================================

# Load the tidyverse framework

library(tidyverse)
# Import the complete FAO global production dataset.
# Preserve identification codes as character variables.

production_raw <- read_csv(
  "data/workshop3/Global_production_quantity.csv",
  col_types = cols(
    .default = col_character(),
    PERIOD = col_integer(),
    VALUE = col_double()
  )
)

# Examine the dimensions and structure

dim(production_raw)

glimpse(production_raw)

# Check for data parsing problems

problems(production_raw)
# Import production source classifications

production_source <- read_csv(
  "data/workshop3/CL_FI_PRODUCTION_SOURCE_DET.csv",
  show_col_types = FALSE
)

# Import water area classifications

waterarea_groups <- read_csv(
  "data/workshop3/CL_FI_WATERAREA_GROUPS.csv",
  col_types = cols(.default = col_character())
)

# Import the complete species classification

species_groups <- read_csv(
  "data/workshop3/CL_FI_SPECIES_GROUPS.csv",
  col_types = cols(.default = col_character())
)

# Import measurement unit classifications

unit_groups <- read_csv(
  "data/workshop3/FSJ_UNIT.csv",
  show_col_types = FALSE
)
# Identify the available years

range(production_raw$PERIOD, na.rm = TRUE)

# Identify measurement types

production_raw |>
  count(MEASURE)

# Identify production source categories

production_raw |>
  count(PRODUCTION_SOURCE_DET.CODE)

# Identify marine and inland water classifications

waterarea_groups |>
  distinct(InlandMarine_Group_En)

# Identify species classifications

species_groups |>
  count(Yearbook_Group_En)

# Examine measurement unit definitions

print(unit_groups, n = Inf, width = Inf)
# ============================================================
# SECTION 2 - DATA CLEANING AND WRANGLING
# ============================================================

# Filter production records to match the temporal coverage
# and measurement units of the original published figure.

production_filtered <- production_raw |>
  filter(
    PERIOD >= 1950,
    PERIOD <= 2022,
    MEASURE == "Q_tlw"
  )

# Examine the filtered dataset

dim(production_filtered)

range(production_filtered$PERIOD)

unique(production_filtered$MEASURE)
# Select the relevant species classification variables.
# These variables will be used to identify aquatic animals
# and exclude groups outside the scope of the original figure.

species_lookup <- species_groups |>
  select(
    `3A_Code`,
    Name_En,
    Scientific_Name,
    Major_Group,
    Yearbook_Group_En,
    ISSCAAP_Group_En
  )

# Examine the species lookup table

glimpse(species_lookup)

# Check for duplicated species identification codes

species_lookup |>
  count(`3A_Code`) |>
  filter(n > 1)
# ------------------------------------------------------------
# PREPARE THE WATER AREA CLASSIFICATION TABLE
# ------------------------------------------------------------

# Select the relevant geographical classification variables.
# These distinguish marine areas from inland waters.

area_lookup <- waterarea_groups |>
  select(
    Code,
    Name_En,
    InlandMarine_Group_En
  ) |>
  rename(
    area_name = Name_En,
    water_environment = InlandMarine_Group_En
  )

# Examine the geographical lookup table

print(area_lookup, n = Inf)

# Check for duplicated geographical codes

area_lookup |>
  count(Code) |>
  filter(n > 1)
# Identify species codes without matching classifications

unmatched_species <- production_filtered |>
  distinct(SPECIES.ALPHA_3_CODE) |>
  anti_join(
    species_lookup,
    by = join_by(SPECIES.ALPHA_3_CODE == `3A_Code`)
  )

print(unmatched_species, n = Inf)

# Identify geographical codes without matching classifications

unmatched_areas <- production_filtered |>
  distinct(AREA.CODE) |>
  anti_join(
    area_lookup,
    by = join_by(AREA.CODE == Code)
  )

print(unmatched_areas, n = Inf)
# ------------------------------------------------------------
# IDENTIFY SPECIES EXCLUSIONS
# ------------------------------------------------------------

# Examine amphibians and reptiles to identify groups
# excluded from the original FAO figure.

species_lookup |>
  filter(Major_Group == "AMPHIBIA, REPTILIA") |>
  distinct(ISSCAAP_Group_En, Yearbook_Group_En) |>
  print(n = Inf, width = Inf)
# ============================================================
# SECTION 3 - RELATIONAL JOINS AND DATA CLASSIFICATION
# ============================================================

# Join production records with species classifications.
# The species identification code is the common joining key.

production_taxonomic <- production_filtered |>
  left_join(
    species_lookup,
    by = join_by(SPECIES.ALPHA_3_CODE == `3A_Code`),
    relationship = "many-to-one"
  )

# Examine the joined dataset

dim(production_taxonomic)

glimpse(production_taxonomic)
# Join the geographical classification to identify
# production occurring in marine areas and inland waters.

production_master <- production_taxonomic |>
  left_join(
    area_lookup,
    by = join_by(AREA.CODE == Code),
    relationship = "many-to-one"
  )

# Examine the master dataset

dim(production_master)

glimpse(production_master)
# Confirm that the joins have not duplicated production records.

nrow(production_master) == nrow(production_filtered)

# Check for missing species classifications.

sum(is.na(production_master$Yearbook_Group_En))

# Check for missing geographical classifications.

sum(is.na(production_master$water_environment))

# Check for missing production quantities.

sum(is.na(production_master$VALUE))
# Examine the species groups represented in the production data.

production_master |>
  group_by(Yearbook_Group_En) |>
  summarise(
    observations = n(),
    total_production = sum(VALUE, na.rm = TRUE),
    .groups = "drop"
  ) |>
  print(n = Inf, width = Inf)
# Examine the relationship between production methods
# and geographical water environments.

production_master |>
  count(
    PRODUCTION_SOURCE_DET.CODE,
    water_environment
  ) |>
  print(n = Inf, width = Inf)
# ============================================================
# SECTION 4 - FINAL SPECIES AND PRODUCTION CLASSIFICATION
# ============================================================

# AI-assisted code developed for the selected FAO dataset.
# Retain aquatic animals within the scope of the original
# published FAO figure.

production_animals <- production_master |>
  filter(
    str_starts(Yearbook_Group_En, "Aquatic animals")
  )

# Examine the filtered dataset.

dim(production_animals)

# Confirm the remaining species classifications.

production_animals |>
  count(Yearbook_Group_En)

# Examine the remaining major taxonomic groups.

production_animals |>
  count(Major_Group)
# Check the remaining amphibian and reptile classifications.

production_animals |>
  filter(Major_Group == "AMPHIBIA, REPTILIA") |>
  count(ISSCAAP_Group_En)

# Check whether any excluded taxonomic groups remain.

production_animals |>
  filter(
    Major_Group %in% c(
      "MAMMALIA",
      "PLANTAE AQUATICAE"
    ) |
      ISSCAAP_Group_En == "Crocodiles and alligators"
  ) |>
  count(Major_Group, ISSCAAP_Group_En)
# Classify production records into the four categories
# represented in the original FAO stacked area plot.

production_classified <- production_animals |>
  mutate(
    production_category = case_when(
      PRODUCTION_SOURCE_DET.CODE == "CAPTURE" &
        water_environment == "Marine areas" ~
        "Capture fisheries - marine areas",
      
      PRODUCTION_SOURCE_DET.CODE == "CAPTURE" &
        water_environment == "Inland waters" ~
        "Capture fisheries - inland waters",
      
      PRODUCTION_SOURCE_DET.CODE %in%
        c("FRESHWATER", "BRACKISHWATER", "MARINE") &
        water_environment == "Marine areas" ~
        "Aquaculture - marine areas",
      
      PRODUCTION_SOURCE_DET.CODE %in%
        c("FRESHWATER", "BRACKISHWATER", "MARINE") &
        water_environment == "Inland waters" ~
        "Aquaculture - inland waters",
      
      TRUE ~ NA_character_
    )
  )

# Examine the four production categories.

production_classified |>
  count(production_category) |>
  print(n = Inf, width = Inf)
# Check the dimensions of the classified dataset.

dim(production_classified)

# Check for unclassified production records.

sum(is.na(production_classified$production_category))

# Confirm that classification has not changed the row count.

nrow(production_classified) == nrow(production_animals)

# Confirm that production quantities remain unchanged.

sum(production_classified$VALUE) ==
  sum(production_animals$VALUE)
# ============================================================
# SECTION 5 - ANNUAL PRODUCTION AGGREGATION
# ============================================================

# Aggregate production quantities by year and production
# category and convert tonnes into million tonnes.

annual_production <- production_classified |>
  group_by(PERIOD, production_category) |>
  summarise(
    production_tonnes = sum(VALUE, na.rm = TRUE),
    .groups = "drop"
  ) |>
  mutate(
    production_million_tonnes = production_tonnes / 1000000
  ) |>
  arrange(PERIOD, production_category)

# Examine the annual production dataset.

dim(annual_production)

glimpse(annual_production)

head(annual_production)
# Confirm the temporal coverage.

range(annual_production$PERIOD)

# Confirm the number of production categories.

n_distinct(annual_production$production_category)

# Confirm the number of years.

n_distinct(annual_production$PERIOD)

# Check for missing values.

sum(is.na(annual_production))

# Confirm that aggregation preserves total production.

all.equal(
  sum(annual_production$production_tonnes),
  sum(production_classified$VALUE)
)
# Examine production quantities for the final year
# represented in the original FAO figure.

annual_production |>
  filter(PERIOD == 2022) |>
  select(
    production_category,
    production_million_tonnes
  ) |>
  print(n = Inf, width = Inf)

# Calculate total global aquatic animal production in 2022.

annual_production |>
  filter(PERIOD == 2022) |>
  summarise(
    total_million_tonnes = sum(production_million_tonnes)
  )
# Calculate total capture fisheries and aquaculture
# production for comparison with the original figure.

annual_production |>
  filter(PERIOD == 2022) |>
  mutate(
    production_type = if_else(
      str_starts(production_category, "Capture"),
      "Capture fisheries",
      "Aquaculture"
    )
  ) |>
  group_by(production_type) |>
  summarise(
    total_million_tonnes = sum(production_million_tonnes),
    .groups = "drop"
  )
# ============================================================
# SECTION 6 - RECONSTRUCTION OF THE ORIGINAL FAO FIGURE
# ============================================================


# Establish the production category order to match
# the original published figure.

annual_production <- annual_production |>
  mutate(
    production_category = factor(
      production_category,
      levels = c(
        "Capture fisheries - marine areas",
        "Capture fisheries - inland waters",
        "Aquaculture - marine areas",
        "Aquaculture - inland waters"
      )
    )
  )

# Verify the production category order.

levels(annual_production$production_category)

# Confirm that factor conversion has not introduced
# missing values.

sum(is.na(annual_production$production_category))
# Define a colour palette approximating the original
# FAO publication.

fao_colours <- c(
  "Capture fisheries - marine areas" = "#AFCEE7",
  "Capture fisheries - inland waters" = "#087EBA",
  "Aquaculture - marine areas" = "#D9A0B8",
  "Aquaculture - inland waters" = "#B2386B"
)

# Examine the defined colour palette.

fao_colours
# Reconstruct the original FAO stacked area chart
# using annual global aquatic animal production.

original_reconstructed_plot <- ggplot(
  annual_production,
  aes(
    x = PERIOD,
    y = production_million_tonnes,
    fill = production_category
  )
) +
  geom_area(
    position = position_stack(reverse = TRUE),
    colour = NA
  ) +
  scale_fill_manual(
    values = fao_colours
  ) +
  scale_x_continuous(
    breaks = seq(1950, 2022, by = 8),
    limits = c(1950, 2022),
    expand = c(0, 0)
  ) +
  scale_y_continuous(
    breaks = seq(0, 200, by = 40),
    limits = c(0, 200),
    expand = c(0, 0)
  ) +
  labs(
    title = paste(
      "World fisheries and aquaculture production",
      "of aquatic animals"
    ),
    x = NULL,
    y = "Million tonnes",
    fill = NULL,
    caption = paste(
      "Source: FAO FishStat global production data.",
      "Reconstructed for MB5370 Workshop 3."
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 14
    ),
    panel.background = element_rect(
      fill = "#EEEEEE",
      colour = NA
    ),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_line(
      colour = "grey50"
    ),
    axis.text = element_text(
      colour = "black"
    ),
    legend.position = "bottom",
    legend.text = element_text(size = 9),
    plot.caption = element_text(
      hjust = 0,
      size = 9
    )
  ) +
  guides(
    fill = guide_legend(nrow = 2, byrow = TRUE)
  )

# Display the reconstructed figure.

original_reconstructed_plot
# ============================================================
# SECTION 7 - IMPROVED SCIENTIFIC VISUALISATION
# ============================================================

# Create an alternative time-series visualisation to improve
# comparisons between individual production categories.

improved_plot <- ggplot(
  annual_production,
  aes(
    x = PERIOD,
    y = production_million_tonnes,
    colour = production_category
  )
) +
  geom_line(linewidth = 1.1) +
  scale_colour_manual(
    values = c(
      "Capture fisheries - marine areas" = "#0072B2",
      "Capture fisheries - inland waters" = "#56B4E9",
      "Aquaculture - marine areas" = "#D55E00",
      "Aquaculture - inland waters" = "#009E73"
    )
  ) +
  scale_x_continuous(
    breaks = seq(1950, 2020, by = 10)
  ) +
  labs(
    title = "Global fisheries and aquaculture production",
    subtitle = "Production trends by method and environment, 1950–2022",
    x = "Year",
    y = "Production (million tonnes)",
    colour = NULL,
    caption = "Source: FAO FishStat global production data."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 16),
    plot.subtitle = element_text(size = 11),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    legend.position = "bottom",
    legend.text = element_text(size = 10),
    plot.caption = element_text(hjust = 0)
  ) +
  guides(
    colour = guide_legend(nrow = 2, byrow = TRUE)
  )

# Display the improved scientific visualisation.

improved_plot
# ============================================================
# SECTION 8 - EXPORT FINAL DELIVERABLES
# ============================================================

# Save the processed dataset and both scientific visualisations
# for reproducible reporting and ePortfolio presentation.

# Create the Workshop 3 output directory.

dir.create(
  "outputs/workshop3",
  recursive = TRUE,
  showWarnings = FALSE
)

# Export the annual production dataset as a CSV file.

write_csv(
  annual_production,
  "outputs/workshop3/annual_production.csv"
)

# Save the dataset in RDS format.

saveRDS(
  annual_production,
  "outputs/workshop3/annual_production.rds"
)

# Export the reconstructed original FAO figure.

ggsave(
  filename = "outputs/workshop3/original_reconstructed_plot.png",
  plot = original_reconstructed_plot,
  width = 12,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Export the improved scientific visualisation.

ggsave(
  filename = "outputs/workshop3/improved_plot.png",
  plot = improved_plot,
  width = 12,
  height = 8,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Verify that all output files have been created.

list.files("outputs/workshop3")
