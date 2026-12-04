################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Gina Hird & Josue Hernandez
################################################################################

# Load Packages
library(shiny)
library(ggplot2)
library(tidyverse)
library(vroom)
library(dplyr)

alzheimers = vroom("Data/alzheimers_disease_data.csv") %>% mutate(Diagnosis= factor(Diagnosis, 
                                                                                    levels = c(1, 0),
                                                                                    labels = c("Yes", "No")))

# Define UI for application that draws a histogram
ui <- fluidPage(
  
  titlePanel("Effect of Lifestyle Factors on Alzheimers"),
  
  # Sidebar with a slider input for number of bins 
  sidebarLayout(
    sidebarPanel(
      selectInput("lifestylefactor",
                  "Select Lifestyle Factor:",
                  choices =c("BMI", "PhysicalActivity", "DietQuality")),
      selectInput("diag", "Diagnosed with Alzheimers?: ", choices = c("Yes", "No"))
    ),
    
    # Show a plot of the generated distribution
    mainPanel(
      plotOutput("scatterplot"),
      tableOutput("tab1yes"),
      verbatimTextOutput("summary"),
      verbatimTextOutput("twosamplettest")
    )
  )
)

# Define server logic required to draw a histogram
server <- function(input, output) {
  
  filteredData = reactive(alzheimers %>% select(Age, input$lifestylefactor, Diagnosis) %>% filter(Diagnosis == input$diag))
  
  output$tab1yes <- renderTable(expr = head(filteredData () , 10))  
  output$scatterplot <- renderPlot({
    filteredData() %>% ggplot(aes(x = Age, y = filteredData()[[input$lifestylefactor]] )) +
      geom_point()})
  output$summary <- renderPrint(summary(filteredData()[[input$lifestylefactor]]))
}

# Run the application 
shinyApp(ui = ui, server = server)
