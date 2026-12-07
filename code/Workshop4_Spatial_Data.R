# ============================================================
# MB5370 - Techniques in Marine Science 1
# Module: R for Marine Science
# Workshop 4 - Spatial Data in R
#
# Author: Christo Potteparambil Nijo
#
# Objective:
# Explore spatial data handling, coordinate reference systems,
# thematic mapping and scientific visualisation using R.
#
# Case Study:
# Spatial distribution of copepod species richness in
# Australian waters and the Southern Ocean.
#
# Data Source:
# Australian Continuous Plankton Recorder (AusCPR)
# Modified dataset provided through the workshop materials.
# ============================================================
# ============================================================
# 4.4 - Installing and Loading Spatial R Packages
# ============================================================

# Install packages if required
# install.packages("sf")
# install.packages("terra")
# install.packages("tmap")

# Load into R library
library(tidyverse)
library(sf) # Simple features
library(terra) # For raster data
library(tmap) # Thematic maps
# ============================================================
# 4.6 - Downloading and Loading the Spatial Dataset
# ============================================================

# Load the raw copepod species richness dataset
dat <- read_csv("data/workshop 4/data-for-course/copepods_raw.csv")

# Inspect the imported dataset
dat
# ============================================================
# 4.7 - Data Exploration
# ============================================================

# ------------------------------------------------------------
# Check Coordinates
# ------------------------------------------------------------

# Visualise sampling locations coloured by copepod species richness
ggplot(dat) +
  aes(x = longitude, y = latitude, color = richness_raw) +
  geom_point()
# ------------------------------------------------------------
# Check for Other Patterns
# ------------------------------------------------------------

# Explore the relationship between latitude and copepod species richness
ggplot(dat, aes(x = latitude, y = richness_raw)) +
  stat_smooth() +
  geom_point()
# ============================================================
# 4.8 - Getting Going with Maps
# ============================================================

# Convert copepod sampling coordinates into simple spatial features
sdat <- st_as_sf(dat, coords = c("longitude", "latitude"),
                 crs = 4326)
# ============================================================
# 4.9 - Coordinate Reference Systems
# ============================================================

# Define the WGS84 coordinate reference system
crs4326 <- st_crs(4326)

# Inspect the complete coordinate reference system
crs4326

# Extract the name of the coordinate reference system
crs4326$Name

# Inspect the CRS in Well-Known Text (WKT) format
crs4326$wkt
# ============================================================
# 4.10 - Feature Collection (Points)
# ============================================================

# Inspect the spatial simple features collection
sdat
# ============================================================
# 4.11 - Cartography
# ============================================================

# ------------------------------------------------------------
# Plot Copepod Species Richness
# ------------------------------------------------------------

# Visualise the spatial distribution of raw species richness
plot(sdat["richness_raw"])
# ------------------------------------------------------------
# Plot All Spatial Attributes
# ------------------------------------------------------------

# Generate individual maps for the dataset attributes
plot(sdat)
# ============================================================
# 4.12 - Thematic Maps for Communication
# ============================================================

# ------------------------------------------------------------
# Create a Thematic Map of Copepod Species Richness
# ------------------------------------------------------------

# Map sampling locations coloured by raw species richness
tm_shape(sdat) +
  tm_dots(col = "richness_raw")
# ------------------------------------------------------------
# Customise the Species Richness Colour Ramp
# ------------------------------------------------------------

# Apply a colour palette to distinguish species richness
tm1 <- tm_shape(sdat) +
  tm_dots(
    fill = "richness_raw",
    fill.scale = tm_scale_intervals(values = "viridis")
  )

# Display the customised thematic map
tm1
# ------------------------------------------------------------
# Save the Thematic Map
# ------------------------------------------------------------

# Export the customised species richness map
tmap_save(tm1, filename = "outputs/workshop4/Richness-map.png",
          width = 600, height = 600)
# ============================================================
# 4.13 - Mapping Spatial Polygons as Layers
# ============================================================

# ------------------------------------------------------------
# Loading Shapefiles
# ------------------------------------------------------------

# Import Australian land boundary polygons
aus <- st_read("data/workshop 4/data-for-course/spatial-data/Aussie/Aussie.shp")

# Import Australian continental shelf polygons
shelf <- st_read("data/workshop 4/data-for-course/spatial-data/aus_shelf/aus_shelf.shp")

# Inspect the Australian spatial dataset
aus
# ------------------------------------------------------------
# Mapping Your Polygons
# ------------------------------------------------------------

# Visualise the Australian continental shelf polygons
tm_shape(shelf) +
  tm_polygons()
# ------------------------------------------------------------
# Combining Multiple Spatial Layers
# ------------------------------------------------------------

# Combine continental shelf, Australian boundaries
# and copepod sampling locations
tm_shape(shelf, bbox = sdat) +
  tm_polygons() +
  tm_shape(aus) +
  tm_polygons() +
  tm_shape(sdat) +
  tm_dots()
# ============================================================
# 4.14 - Exploring tmap
# ============================================================

# ------------------------------------------------------------
# Customising the Map Style
# ------------------------------------------------------------

# Apply the beaver map style
tmap_style("beaver")

# Recreate the layered spatial map using the new style
tm_shape(shelf, bbox = sdat) +
  tm_polygons() +
  tm_shape(aus) +
  tm_polygons() +
  tm_shape(sdat) +
  tm_dots()
# ------------------------------------------------------------
# Exploring tmap Documentation
# ------------------------------------------------------------

# Access the tmap package documentation
?tmap

# Open the introductory tmap vignette
vignette(package = "tmap")
# ============================================================
# 4.15 - Exporting Your Map
# ============================================================

# Create the final customised copepod species richness map
tmap_style("white")

final_map <- tm_shape(shelf, bbox = sdat) +
  tm_polygons(fill = "lightblue") +
  tm_shape(aus) +
  tm_polygons(fill = "grey85") +
  tm_shape(sdat) +
  tm_dots(
    fill = "richness_raw",
    fill.scale = tm_scale_intervals(values = "viridis"),
    fill.legend = tm_legend(title = "Species Richness")
  )

# Display the final customised map
final_map
# Export the final customised spatial map
tmap_save(
  final_map,
  filename = "outputs/workshop4/Final_Copepod_Richness_Map.png",
  width = 2400,
  height = 1800,
  units = "px",
  dpi = 300
)
# ============================================================
# 4.16 - Workshop Summary
# ============================================================

# Workshop learning outcomes:
# - Imported and explored marine ecological datasets.
# - Converted geographic coordinates into simple features.
# - Examined coordinate reference systems using WGS84.
# - Visualised spatial patterns in copepod species richness.
# - Imported Australian land and continental shelf shapefiles.
# - Combined multiple spatial layers using tmap.
# - Customised thematic maps and colour palettes.
# - Exported high-resolution spatial visualisations.

# Potential future applications:
# - Import sea surface temperature raster data using terra.
# - Extract environmental values at sampling locations.
# - Investigate relationships between environmental conditions
#   and marine species richness.

# ============================================================
# End of Workshop 4 - Spatial Data in R
# ============================================================