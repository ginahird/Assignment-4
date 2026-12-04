################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Gina Hird & Josue Hernandez
################################################################################

# Research Question:
## ADD ##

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
# Per Kaggle Descriptors - 
## Diagnosis: Diagnosis status for Alzheimer's Disease, where 0 indicates No and 1 indicates Yes.
## Gender: Gender of the patients, where 0 represents Male and 1 represents Female.

alz <- alz %>%
  mutate(Diagnosis = factor(Diagnosis, levels = c(0, 1), labels = c("No", "Yes")),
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
      selectInput("factor", "Lifestyle factor:",
                  choices = c("Physical Activity" = "PhysicalActivity",
                              "BMI" = "BMI",
                              "Diet Quality" = "DietQuality")),
      selectInput("diag", "Diagnosed with Alzheimers?: ", choices = c("Yes", "No"))
    ),
    
    # Show a plot of the generated distribution
    mainPanel(
      plotOutput("scatterplot"),
      tableOutput("tab1"),
      verbatimTextOutput("summary")
    )
  )
)

# Define server logic required to draw a histogram
server <- function(input, output) {
  
  filteredData = reactive(alz %>% select(Age, input$factor, Diagnosis) %>% filter(Diagnosis == input$diag))
  
  output$tab1 <- renderTable(expr = head(filteredData () , 10))  
  output$scatterplot <- renderPlot({
    filteredData() %>% ggplot(aes(x = Age, y = filteredData()[[input$factor]] )) +
      geom_point()})
  output$summary <- renderPrint(summary(filteredData()[[input$factor]]))
}

# Run the application 
shinyApp(ui = ui, server = server)
