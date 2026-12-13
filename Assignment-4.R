################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Gina Hird & Josue Hernandez
################################################################################

# Research Question:
## Do adults who live a "healthier" lifestyle have a lower rate of Alzheimer's 
## disease?

################################################################################
# Load Packages
################################################################################
library(shiny)
library(ggplot2)
library(dplyr)
library(ggpubr)
library(shinythemes)
library(DT)
library(effsize)
library(effectsize)

################################################################################
# Load Data
################################################################################

# Kaggle: Alzheimer's Disease Dataset
# https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset
alz <- read.csv("alzheimers_disease_data.csv", header = TRUE)


################################################################################
# Data cleaning
################################################################################

# There are a number of variables recorded as binary that we want to be labeled
# in the output
# Per Kaggle Descriptors -
## Diagnosis: Diagnosis status for Alzheimer's Disease, where 0 indicates No and 1 indicates Yes.
## Gender: Gender of the patients, where 0 represents Male and 1 represents Female.

alz <- alz %>%
  mutate(Diagnosis = factor(Diagnosis, levels = c(0, 1), labels = c("No", "Yes")),
         Gender = factor(Gender, levels = c(0,1), labels = c("Male", "Female"))
  )

################################################################################
# Input choices
################################################################################

#creating display labels for columns
lifestyle_choices <- c("Physical Activity" = "PhysicalActivity",
                       "BMI" = "BMI",
                       "Diet Quality" = "DietQuality",
                       "Sleep Quality" = "SleepQuality")

assessment_choices <- c("Mini-Mental State Exam" = "MMSE",
                        "Functional Assessment" = "FunctionalAssessment")

diag_colors <- c("No" = "#325D88", "Yes" = "#F47C3C")

plot_theme <- theme_minimal(base_size = 14) +
  theme(plot.title = element_text(face = "bold", size = 16))
################################################################################
# UI
################################################################################

ui <- fluidPage(
  title = "Alzheimer's Disease Data Explorer",
  theme = shinytheme("sandstone"),
  tags$head(tags$style(HTML(".well table { background-color: white; }"))),
  
  #Header
  div(style = "background-color: #3E3F3A; color: white; padding: 20px 30px;
      margin: 0 -15px 20px -15px;",
      h2("Alzheimer's Disease Data Explorer", style = "margin: 0;"),
      p("Do adults who live a \"healthier\" lifestyle have a lower rate of Alzheimer's disease?",
        style = "margin: 6px 0 0; color: #DFD7CA;")
  ),
  
  sidebarLayout(
    
    # Inputs
    sidebarPanel(
      selectInput("factor", "Lifestyle factor:", choices = lifestyle_choices),
      selectInput("assessment", "Cognitive or Functional Assessment:",
                  choices = assessment_choices),
      sliderInput("age", "Age Range: ", min=60, max=90, value = c(60, 90)),
      checkboxGroupInput("gender", "Choose Genders: ", choices = c("Male", "Female"),
                         selected = c("Male", "Female"))
    ),
    
    # Outputs
    mainPanel(
      tabsetPanel(                            ###<- creating tabs
        tabPanel("About",
                 br(),
                 wellPanel(
                    h3("Research Question"),     ###<- creating header for About page
                    p("Do adults who live a \"healthier\" lifestyle have a lower rate of Alzheimer's disease?")
                 ),
                 wellPanel(
                    h3("Data"),
                    p("🧠 Alzheimer's Disease Dataset 🧠: Comprehensive Health Information for Alzheimer's Disease"),
                    p("\"This dataset contains extensive health information for 2,149 patients, each uniquely identified with IDs ranging from 4751 to 6900. The dataset includes demographic details, lifestyle factors, medical history, clinical measurements, cognitive and functional assessments, symptoms, and a diagnosis of Alzheimer's Disease. The data is ideal for researchers and data scientists looking to explore factors associated with Alzheimer's, develop predictive models, and conduct statistical analyses.\""),
                    p(a(href = "https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset",
                        target = "_blank",
                        "View on Kaggle"))
                 ),
                 wellPanel(
                    h3("How to Use"),
                    p("Use the side panel to choose a lifestyle factor to stratify by Alzheimer's diagnosis and choose a cognitive/functional assessment; the data can further filter participants by age range and gender. All outputs across all tabs will be automatically updated based on the selected inputs."),
                    p(strong("Plots:"), "a box plot of the selected lifestyle factor by Alzheimer's diagnosis, a scatter plot of the selected lifestyle factor against the selected assessment score, and a bar plot with the percentage of patients with an Alzheimer's diagnosis in each quartile of the lifestyle factor."),
                    p(strong("Summary Statistics:"), " descriptive statistics for the selected lifestyle factor by Alzheimer's diagnosis and the Alzheimer's rate for each quartile."),
                    p(strong("Statistical Tests:"), "a two sample t-test comparing the selected lifestyle factor between Alzheimer's diagnosis groups, and a chi-square test of whether the Alzheimer's rate differs across quartiles. Both tests provide a plain language read-out of the findings with the relative effect size."),
                    p(strong("Data:"), "a table of the data filtered by current selections, sortable and searchable; a .csv of the current table is downloadable via the button.")
                 )
        ),
        tabPanel("Plots",
                 tabsetPanel(
                   ### Plot 1 - boxplot of factor by Diagnosis
                   tabPanel("Box Plot",
                            br(),
                            wellPanel(plotOutput("plot1"))
                   ),
                   
                   ### Plot 2 - scatterplot of factor vs assessment, faceted by Diagnosis
                   tabPanel("Scatter Plot",
                            br(),
                            wellPanel(plotOutput("scatterplot"))
                   ),
                   ### Plot 3 - Alzheimer's rate by quartile
                   tabPanel("Bar Plot",
                            br(),
                            wellPanel(plotOutput("barplot"))
                   )
                 )
        ),
        tabPanel("Summary Statistics",
                 br(),
                 ### Summary 1 of factor
                 wellPanel(
                   h4(textOutput("summaryTitle")),
                   tableOutput("summary")
                 ),
                 
                 ## Summary 2 - Alz rate by factor
                 wellPanel(
                   h4(textOutput("summary2Title")),
                   tableOutput("summary2")
                 )
                 
        ),
        tabPanel("Statistical Tests",
                 tabsetPanel(
                   tabPanel("T-test",
                            br(),
                            ## Statistical Test 1 - t-test
                            wellPanel(
                              h4("Two-Sample T-test"),
                              textOutput("ttestdescription"),
                              textOutput("ttestdescription2"),
                              tableOutput("ttest"),
                              h5(strong(textOutput("ttestResult")))
                            )
                   ),
                   
                   ## Statistical Test 2 - chi-square
                   tabPanel("Chi-square Test",
                            br(),
                            wellPanel(
                              h4("Chi-square Test"),
                              p(textOutput("chisqdescription")),
                              p(textOutput("chisqdescription2")),
                              div(textOutput("bminote"), style = "font-style: italic;"),
                              tableOutput("contingency"),
                              tableOutput("chisquare"),
                              h5(strong(textOutput("chisqResult")))
                            )
                   )
                 )
                 ),
        
        tabPanel("Data",
                 br(),
                 wellPanel(
                   h4("Filtered Data"),
                   p("The data being presented is filtered by the current age and gender selections."),
                   downloadButton("downloadData", "Download filtered data (.csv)"),
                   br(), br(),
                   DTOutput("dataTable")
                 )
        )
        )
      )
    )
  )




################################################################################
# Server
################################################################################

server <- function(input, output) {
  
  # Reactive data
  ## Data used by all outputs, filtered by the age and gender inputs
  filteredData <- reactive({
    
    ## Defensive programming check: setting app to default to both genders checked
    ## if neither box is checked so the app doesn't throw an error
    
    gender_sel <- if(length(input$gender) == 0) c("Male", "Female") else input$gender
    alz %>%
      select(Age, Gender, Diagnosis, all_of(c(input$factor, input$assessment))) %>%
      filter(Gender %in% gender_sel,
             between(Age, input$age[1], input$age[2])) })
  #Data used for the two sample t-test, filtered by the lifestyle factor input 
  #for non-Alzheimer's subgroup.  
  FactorbyDiagNo <- reactive({ 
    filteredData() %>% select(Diagnosis, input$factor) %>% filter(Diagnosis == "No") })
  
  #Data used for the two sample t-test, filtered by the lifestyle factor input 
  #for Alzheimer's subgroup. 
  FactorbyDiagYes <- reactive({ 
    filteredData() %>% select(Diagnosis, input$factor) %>% filter(Diagnosis == "Yes") })
  
  # Plots tab
  ## Plot 1 - boxplot of lifestyle factor by Diagnosis
  output$plot1 <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    
    # Big N for title and small n for axis label
    N <- nrow(filteredData())
    n <- table(filteredData()$Diagnosis)
    x_labels <- setNames(paste0(names(n),"\n(n = ", n, ")"), names(n))
    ggplot(filteredData(), aes(x = Diagnosis, y = .data[[input$factor]], fill = Diagnosis)) +
      geom_boxplot() +
      scale_fill_manual(values=diag_colors)+
      scale_x_discrete(labels = x_labels) +
      labs(title = paste0(factor_label, " by Alzheimer's Diagnosis (N = ", N, ")"),
           x = "Alzheimer's Diagnosis",
           y = factor_label) +
      plot_theme +
      theme(legend.position = "none")
  })
  
  ## Plot 2 - scatterplot of lifestyle factor vs assessment, by Diagnosis
  output$scatterplot <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    assessment_label <- names(assessment_choices)[assessment_choices == input$assessment]
    N <- nrow(filteredData())
    ggplot(filteredData(), aes(x = .data[[input$factor]], y = .data[[input$assessment]], color = Diagnosis)) +
      geom_point() + 
      geom_smooth(method = "lm", se= FALSE, color="#3E3F3A") +
      scale_color_manual(values = diag_colors) +
      stat_cor(aes(label = paste(after_stat(rr.label), after_stat(p.label), sep = "~`,`~")), label.y= -0.6) +
      facet_wrap(~ Diagnosis) +
      labs(title = paste0(assessment_label, " Score by ", factor_label, " and Diagnosis (N = ", N, ")"),
           x = factor_label,
           y = assessment_label) +
      plot_theme +
      theme(legend.position = "none")
  })
  
  ## Plot 3 - bar chart of Alzheimer's rate by quartile
  output$barplot <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    
    barplot_data <- filteredData() %>%
      mutate(Quartile = factor(ntile(.data[[input$factor]], 4),
                               levels = 1:4,
                               labels = c("Q1", "Q2", "Q3", "Q4"))) %>%
      group_by(Quartile) %>%
      summarise(n = n(),
                pct_alz = 100 * mean(Diagnosis == "Yes"))
    
    N <- sum(barplot_data$n)
    x_labels <- setNames(paste0(barplot_data$Quartile, "\n(n = ", barplot_data$n, ")"),
                         barplot_data$Quartile)
    
    ggplot(barplot_data, aes(x = Quartile, y = pct_alz)) +
      geom_col(fill = diag_colors["Yes"]) +
      scale_x_discrete(labels=x_labels) +
      labs(title = paste0("% with Alzheimer's by ", factor_label, " Quartile (N = ", N, ")"),
           x = paste0(factor_label, " Quartile"),
           y = "% with Alzheimer's") +
      plot_theme
  })
  
  # Summary Statistics tab
  ## Summary 1 - lifestyle factor by Diagnosis
  output$summaryTitle <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0(factor_label, " by Alzheimer's Diagnosis")
  })
  output$summary <- renderTable({
    filteredData() %>%
      group_by(Diagnosis) %>%
      summarise(n = n(),
                Mean = mean(.data[[input$factor]], na.rm = TRUE),
                SD = sd(.data[[input$factor]], na.rm = TRUE),
                Median = median(.data[[input$factor]], na.rm = TRUE),
                Min = min(.data[[input$factor]], na.rm = TRUE),
                Max = max(.data[[input$factor]], na.rm = TRUE)) %>%
      mutate(Diagnosis = ifelse(Diagnosis == "Yes", "Alzheimer's", "No Alzheimer's"))
  }, striped = FALSE, hover = TRUE, align = "c", digits = 2, width = "100%")
  
  ## Summary 2 - Alzheimer's rate by quartile for factor
  output$summary2Title <-renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0("Alzheimer's Rate by ", factor_label, " Quartile")
  })
  output$summary2 <- renderTable({
    filteredData() %>% 
      mutate(Quartile = factor(ntile(.data[[input$factor]], 4),
                               levels = 1:4,
                               labels = c("Q1", "Q2", "Q3", "Q4"))) %>%
      group_by(Quartile) %>%
      summarise(Range = paste0(round(min(.data[[input$factor]]),1), "-",
                               round(max(.data[[input$factor]]),1)),
                N = n(),
                "Alzheimer's (n)" = sum(Diagnosis == "Yes"),
                "% Alzheimer's" = paste0(round(100 * mean(Diagnosis == "Yes"),1), "%"))
  }, striped = FALSE, hover = TRUE, align = "c", digits = 2, width = "100%")
  
  # Statistical Test tab
  ## Test 1 description
  output$ttestdescription <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0("The following two-sample t-test assesses whether there is 
           a significant difference in the mean ", factor_label, 
           " between those with and without Alzheimer's (alternative = 
           two-sided, alpha = 0.05, equal variance = FALSE).")
    
  })  
  output$ttestdescription2 <- renderText({
    n_no <- length(FactorbyDiagNo()[[input$factor]])
    n_yes <- length(FactorbyDiagYes()[[input$factor]])
    paste0("Group sizes are n = ",
           n_no, " (No Alzheimer's) and n = ", n_yes, " (Alzheimer's) so the Central Limit Theorem applies (n > 30) and the sample means are approximately normal. Welch's t-test is used so equal variance is not assumed.")
    
  })
  ## Test 1
  ttest_factors <- reactive({ 
    t.test(FactorbyDiagNo()[[input$factor]], FactorbyDiagYes()[[input$factor]],
           alternative = "two.sided",
           var.equal = FALSE,
           conf.level = .95) })
     ## Calculating Cohen's d (effect size) as modeled in BHDS2000: |difference of means|/pooled sd
    cohen_d_factor <- reactive({
      cohen.d(FactorbyDiagNo()[[input$factor]], FactorbyDiagYes()[[input$factor]])
    }) 
    
  output$ttest <- renderTable({
    t <- ttest_factors()
    d <- cohen_d_factor()
    
    data.frame(
      "Mean (No Alzheimer's Diagnosis)" = round(t$estimate[1], 2),
      "Mean (Alzheimer's Diagnosis)" = round(t$estimate[2], 2),
      "Difference (No - Yes)" = round(t$estimate[1] - t$estimate[2], 2),
      "95% CI" = paste0("(", round(t$conf.int[1],2), ", ", round(t$conf.int[2], 2), ")"),
      "Cohen's d" = round(abs(d$estimate), 2),
      "Effect size" = as.character(d$magnitude),
      "t" = round(t$statistic, 3),
      "df" = round(t$parameter, 1),
      "p-value" = signif(t$p.value, 3),
      check.names = FALSE
    )
  }, striped = FALSE, hover = TRUE, align = "c", width = "100%")
  
  #Plain language explanation of Test 1
  output$ttestResult <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    p <- ttest_factors()$p.value
    d <- cohen_d_factor()
    
    if (p<0.05){
      paste0("Result: Significant Difference in Mean ", factor_label, " between patients with and without Alzheimer's Diagnosis (p = ", signif(p,3), "); the effect size of this finding is ", as.character(d$magnitude), " (d = ", round(abs(d$estimate), 2), ").")
    } else {
      paste0("Result: No Significant Difference in Mean ", factor_label, " between patients with and without Alzheimer's Diagnosis (p = ", signif(p,3), ").")
    }
  })
  
  ## Test 2 Description
  output$chisqdescription <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0("The following Chi-square Test assesses whether a significant
                   difference exists between the observed and expected counts for 
                   those with and without Alzheimer's across ", factor_label, " quartiles (Q1 = lowest ", factor_label, ", Q4 = highest ", factor_label, ").")
  })
  output$chisqdescription2 <- renderText({
    min_expected <- min(chisq_data()$expected)
    paste0("Chi-squared assumes that all expected counts are at least 5. Here, the smallest expected count is ", round(min_expected, 1),
           " so conditions are ", ifelse(min_expected>=5, "met.", "not met and interpretations may not be reliable."))
  })
  
  ## highlighting for viewer that high BMI is not good, like the other factors
  output$bminote <- renderText({
    if (input$factor == "BMI"){
      "Note: unlike the other lifestyle factors, a healthy BMI typically falls in the middle of the range, rather than higher or lower being healthier."
    } else {
      ""
    }
  })
  ## Test 2
  contingency_table <- reactive ({ 
    filteredData() %>%
      mutate(Quartile = factor(ntile(.data[[input$factor]], 4),
                               levels = 1:4,
                               labels = c("Q1", "Q2", "Q3", "Q4"))) %>%
      group_by(Quartile) %>% 
      summarise("Alzheimer's (n)" = sum(Diagnosis == "Yes"),
                "non-Alzheimer's (n)" = sum(Diagnosis == "No"),
                Total = n() ) })
  
  output$contingency <- renderTable ({ contingency_table() }, striped = FALSE, hover = TRUE, align = "c", width = "100%")
  
  chisq_data <- reactive({
    df <- filteredData() %>%
      mutate(Quartile = ntile(.data[[input$factor]], 4))
    chisq.test(table(df$Quartile, df$Diagnosis))
  })
  
  cramers_v_factor <- reactive({
    v <- cramers_v(chisq_data()$observed, adjust = FALSE)$Cramers_v
    list(v = v, magnitude = as.character(interpret_cramers_v(v, rules = "cohen1988")))
  })
  
  output$chisquare <- renderTable({
    c <- chisq_data()
    v <- cramers_v_factor()
    data.frame(
      "Chi-square (X²)" = round(c$statistic,3),
      "df" = c$parameter,
      "p-value" = signif(c$p.value,3),
      "Cramér's V" = round(v$v, 3),
      "Effect size" = v$magnitude,
      check.names = FALSE
    )
  }, striped = FALSE, hover = TRUE, align = "c", width = "100%")
  
  #Plain language explanation of Test 2
  output$chisqResult <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    p <- chisq_data()$p.value
    v <- cramers_v_factor()
    
    if (p<0.05){
      paste0("Result: Significant Difference in rate of Alzheimer's across ", factor_label, " Quartiles (p = ", signif(p,3), "); the effect size of this finding is ", v$magnitude, " (V = ", round(v$v, 3), ").")
    } else {
      paste0("Result: No Significant Difference in rate of Alzheimer's across ", factor_label, " Quartiles (p = ", signif(p,3), ").")
    }
  })
  
  ## Data viewing tab
  output$dataTable <-renderDT({
    filteredData()
  }, options = list(pageLength = 10))
  
  ## Download button
  output$downloadData <- downloadHandler(
    filename = function() { "filtered_alzheimers_data.csv"},
    content = function(file) {write.csv(filteredData(), file, row.names = FALSE)}
  )
}

################################################################################
# Run the app
################################################################################
shinyApp(ui = ui, server = server)
