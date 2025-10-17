
# Evan Peepo, HW7, ZOO800 ------------------------------------------------------

library(sf)
library(tidyverse)
library(maptiles)
library(ggspatial)
library(viridis)

sev_plots <- st_read('plot_boundaries/plot_boundaries.shp') #read shapefile

sev_plots <- sev_plots %>% #rename plots
  mutate(plot = recode(plot, 
                       '13' = 'Legacy_45',
                       '12' = 'New_45',
                       '16' = 'Control',
                       '15' = 'New_70',
                       '17' = 'New_90'))
       
# Define area of interest
bbox <- st_bbox(sev_plots) #use my shapefile to specify where I want to map

#get satellite image from esri, zoom to site
sat_map_sev <- get_tiles(bbox, provider = "Esri.WorldImagery", zoom = 18) 

#Overlay shapefile on satellite map
plot_map <- ggplot() +
  layer_spatial(sat_map_sev) +
  layer_spatial(sev_plots, mapping = aes(color = plot), alpha = 0.5, linewidth = 0.6) + #color plots
  theme_void() + #remove background grid
  theme(legend.margin = margin(r = 10), legend.key.size = unit(0.4, 'cm')) + #make room on right side of legend
  scale_color_viridis_d(name = "Plot")  #pick colors
  

#Add scale bar and north arrow
plot_map + annotation_scale(location = 'tr', width_hint = 0.3, style = 'bar',  #adjusting location, appearance
                            text_col = 'white', line_col = 'white', 
                            pad_x = unit(1, 'cm'), pad_y = unit(0.5, 'cm')) +
           annotation_north_arrow(location = 'tl', pad_x = unit(1, 'cm'), pad_y = unit(0.5, 'cm'),
                                  height = unit(1, 'cm'), width = unit(1, 'cm'),
                                  style = north_arrow_orienteering(text_col = 'white'), 
                                  )

#Save plot
ggsave('sev_plots.png', width = 7, height = 5, bg = 'white')

