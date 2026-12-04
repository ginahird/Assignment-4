################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Gina Hird & Josue Hernandez
################################################################################


################################################################################
# Load Packages
################################################################################
library(shiny)
library(ggplot2)
library(dplyr)


################################################################################
# Load Data
################################################################################

# Kaggle: Alzheimer's Disease Dataset
# https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset
alz <- read.csv("alzheimers_disease_data.csv", header = TRUE)


################################################################################
# Data cleaning
################################################################################

# There are a number of variable recorded as binary that we want to be labeled 
# in the output

alz <- alz %>%
  mutate(Diagnosis = factor(Diagnosis, levels = c(0, 1), labels = c("No", "Yes")),
         Smoking = factor(Smoking, levels = c(0,1), labels = c("No", "Yes")),
         Gender = factor(Gender, levels = c(0,1), labels = c("Male", "Female"))
         )
####### ADD: Factor any additional variables as needed 


################################################################################
# UI
################################################################################

ui <- fluidPage(
  titlePanel("Alzheimer's Disease Data Explorer"),
  
  sidebarLayout(
    
    sidebarPanel(
      
    ),
    
    mainPanel(
      tabsetPanel(                            ###<- creating tabs
        tabPanel("About", p("To be added")),
        tabPanel("Plots", p("To be added")),
        tabPanel("Summary Statistics", p("To be added")),
        tabPanel("Statistical Tests", p("To be added"))
      )
    )
  )
)


################################################################################
# Server
################################################################################

server <- function(input, output){
  
}

################################################################################
# Run the app
################################################################################
shinyApp(ui = ui, server = server)