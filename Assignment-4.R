################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Alzheimer's Disease Data Explorer
# Gina Hird & Josue Hernandez
################################################################################

# Research Question:
## Do adults who live a "healthier" lifestyle have a lower rate of Alzheimer's
## disease?

################################################################################
# Load Packages
################################################################################
library(shiny)        #Shiny app framework
library(ggplot2)      #Plots
library(dplyr)        #data manipulation
library(ggpubr)       #stat_cor
library(shinythemes)  #sandstone theme
library(DT)           #data tab
library(effsize)      #cohen.d
library(effectsize)   #cramers_V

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
## Diagnosis: Diagnosis status for Alzheimer's Disease, where 0 indicates No and
## 1 indicates Yes.
## Gender: Gender of the patients, where 0 represents Male and 1 represents Female.

# Converting 0/1 values to labeled factors so we see No/Yes and Male/Female in outputs
alz <- alz %>%
  mutate(
    Diagnosis = factor(
      Diagnosis,
      levels = c(0, 1),
      labels = c("No", "Yes")
    ),
    Gender = factor(
      Gender,
      levels = c(0, 1),
      labels = c("Male", "Female")
    )
  )

################################################################################
# Input choices and global settings
################################################################################

# lifestyle factors we are considering; creating labels that we will use for the 
# dropdown and plots + tables
lifestyle_choices <- c(
  "Physical Activity" = "PhysicalActivity",
  "BMI" = "BMI",
  "Diet Quality" = "DietQuality",
  "Sleep Quality" = "SleepQuality"
)

# assessments we are considering; creating labels that we will use for the 
# dropdown and plots + tables
assessment_choices <- c("Mini-Mental State Exam" = "MMSE",
                        "Functional Assessment" = "FunctionalAssessment")

# assigning consistent plot colors that match the sandstone theme; blue 
# corresponds to no Alzheimer's Diagnosis, orange corresponds to Alzheimer's 
# diagnosis
diag_colors <- c("No" = "#325D88", "Yes" = "#F47C3C")

#ggplot settings for all plots for consistency, larger text and titles
plot_theme <- theme_minimal(base_size = 14) +
  theme(plot.title = element_text(face = "bold", size = 16))

################################################################################
# UI
################################################################################

ui <- fluidPage(
  title = "Alzheimer's Disease Data Explorer",        #tab title
  theme = shinytheme("sandstone"),                    #app theme
  
  # CSS to apply a white background on tables inside of the wellPanel cards
  tags$head(tags$style(
    HTML(".well table { background-color: white; }")
  )),
  
  #Header - displays app title and question in thick banner at the top of page
  div(
    style = "background-color: #3E3F3A; color: white; padding: 20px 30px;
      margin: 0 -15px 20px -15px;",
    h2("Alzheimer's Disease Data Explorer", style = "margin: 0;"),
    p(
      "Do adults who live a \"healthier\" lifestyle have a lower rate of Alzheimer's disease?",
      style = "margin: 6px 0 0; color: #DFD7CA;"
    )
  ),
  
  # Layout - creating a sidebar panel to have the inputs (factor, assessment, 
  # age, gender) and the outputs on the right
  
  sidebarLayout(
    # Inputs (Sidebar Panel)
    sidebarPanel(
      
      # lifestyle factor being chosen to compare across diagnosis groups
      selectInput("factor", "Lifestyle factor:", choices = lifestyle_choices),
      
      # assessment score to plot against the lifestyle factor on the scatter plot
      selectInput("assessment", "Cognitive or Functional Assessment:", choices = assessment_choices),
      
      #age to filter by
      sliderInput(
        "age",
        "Age Range: ",
        min = 60,
        max = 90,
        value = c(60, 90)
      ),
      
      #gender to filter by
      checkboxGroupInput(
        "gender",
        "Choose Genders: ",
        choices = c("Male", "Female"),
        selected = c("Male", "Female")
      )
    ),
    
    # Outputs (Main Panel)
    mainPanel(
      # creating tabs for all different exploratory tests, all tabs have
      # wellPanels for consistency and a clean look
      tabsetPanel(
        
        ########################################################################
        # About tab - research question, data information, instructions
        ########################################################################
        tabPanel("About",
          br(),
          wellPanel(
            h3("Research Question"),
            p("Do adults who live a \"healthier\" lifestyle have a lower rate of Alzheimer's disease?")
          ),
          wellPanel(
            h3("Data"),
            p("🧠 Alzheimer's Disease Dataset 🧠: Comprehensive Health Information for Alzheimer's Disease"),
            p("\"This dataset contains extensive health information for 2,149 patients, each uniquely identified with IDs ranging from 4751 to 6900. The dataset includes demographic details, lifestyle factors, medical history, clinical measurements, cognitive and functional assessments, symptoms, and a diagnosis of Alzheimer's Disease. The data is ideal for researchers and data scientists looking to explore factors associated with Alzheimer's, develop predictive models, and conduct statistical analyses.\""),
            # creating a clickable link to the dataset we used, using _blank to open it in a new tab
            p(a(href = "https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset", target = "_blank", "View on Kaggle"))
          ),
          wellPanel(
            h3("How to Use"),
            p("Use the side panel to choose a lifestyle factor to stratify by Alzheimer's diagnosis and choose a cognitive/functional assessment; the data can further filter participants by age range and gender. All outputs across all tabs will be automatically updated based on the selected inputs."),
            # using "strong" to make the first word bold
            p(strong("Plots:")," a box plot of the selected lifestyle factor by Alzheimer's diagnosis, a scatter plot of the selected lifestyle factor against the selected assessment score, and a bar plot with the percentage of patients with an Alzheimer's diagnosis in each quartile of the lifestyle factor."),
            p(strong("Summary Statistics:")," descriptive statistics for the selected lifestyle factor by Alzheimer's diagnosis and the Alzheimer's rate for each quartile."),
            p(strong("Statistical Tests:")," a two sample t-test comparing the selected lifestyle factor between Alzheimer's diagnosis groups, and a chi-square test of whether the Alzheimer's rate differs across quartiles. Both tests provide a plain language read-out of the findings with the relative effect size."),
            p(strong("Data:"), " a table of the data filtered by current selections, sortable and searchable; a .csv of the current table is downloadable via the button.")
          )
        ),
        
        ########################################################################
        # Plot tab - 3 plots: box plot, scatter plot, bar plot
        ########################################################################
        tabPanel("Plots", 
                # creating additional sub-tabs for each plot so they don't crowd a single page
                tabsetPanel(
                ### Plot 1 - boxplot of lifestyle factor by Diagnosis
                  tabPanel("Box Plot", br(), wellPanel(plotOutput("plot1"))),
          
                ### Plot 2 - scatterplot of lifestyle factor vs assessment, faceted by Diagnosis
                  tabPanel("Scatter Plot", br(), wellPanel(plotOutput("scatterplot"))),
                
                ### Plot 3 - % Alzheimer's rate by quartile of lifestyle factor
                  tabPanel("Bar Plot", br(), wellPanel(plotOutput("barplot")))
                )
        ),
        
        ########################################################################
        # Summary Statistics tab - summary tables with dynamic titles
        ########################################################################
        tabPanel("Summary Statistics",
          br(),
          ## Summary 1 - descriptive statistics of lifestyle factor by diagnosis
          wellPanel(h4(textOutput("summary1Title")), tableOutput("summary1")),
          
          ## Summary 2 - Alz rate by quartile for lifestyle factor
          wellPanel(h4(textOutput("summary2Title")), tableOutput("summary2"))
        ),
        
        ########################################################################
        # Statistical tests - t-test and chi-sq test
        ########################################################################
        tabPanel("Statistical Tests", 
                 # creating additional sub-tabs for each test so they don't crowd a single page
                 tabsetPanel(
                   ## Statistical Test 1 - t-test
                   tabPanel("T-test",
                      br(),
                      wellPanel(
                        h4("Two-Sample T-test"),               #page title
                        textOutput("ttestdescription"),        #explanation of test
                        textOutput("ttestdescription2"),       #explanation of assumptions
                        tableOutput("ttest"),                  #output of t-test
                        h5(strong(textOutput("ttestResult")))  #plain language explanation of results
                      )
                    ),
          
                  ## Statistical Test 2 - chi-square
                  tabPanel("Chi-square Test",
                    br(),
                    wellPanel(
                      h4("Chi-square Test"),                    #page title
                      textOutput("chisqdescription"),           #explanation of test
                      textOutput("chisqdescription2"),          #explanation of assumptions
                      #adding a note about BMI scores for interpretation in italics
                      div(textOutput("bminote"), style = "font-style: italic;"),
                      tableOutput("contingency"),               #observed counts by quartile
                      tableOutput("chisquare"),                 #output of chi-sq
                      h5(strong(textOutput("chisqResult")))     #plain language explanation of results
                    )
                  )
                )
        ),
        
        ########################################################################
        # Data - data exploration tab with download
        ########################################################################
        tabPanel("Data",
          br(),
            wellPanel(
              h4("Filtered Data"),
              p("The data being presented is filtered by the current age and gender selections."),
              downloadButton("downloadData", "Download filtered data (.csv)"),
              br(),
              br(),
              DTOutput("dataTable")
            )
        )
      ) #closing main tabs
    ) #closing mainpanel
  ) #closing sidebar
) #closing fluidpage

################################################################################
# Server
################################################################################

server <- function(input, output) {
  
  ##############################################################################
  # Reactive data
  ##############################################################################
  
  ## Data used by all outputs, filtered by the age and gender inputs; keeps only
  ## applicable columns
  filteredData <- reactive({
    
    ## Defensive programming check: setting app to default to both genders checked
    ## if neither box is checked so the app doesn't throw an error
    gender_sel <- if (length(input$gender) == 0)
      c("Male", "Female")
    else
      input$gender
    alz %>%
      select(Age, Gender, Diagnosis, all_of(c(input$factor, input$assessment))) %>%
      filter(Gender %in% gender_sel,
             between(Age, input$age[1], input$age[2]))
  })
  
  #Data used for the two sample t-test, filtered by the lifestyle factor input
  #for non-Alzheimer's subgroup.
  FactorbyDiagNo <- reactive({
    filteredData() %>% select(Diagnosis, input$factor) %>% filter(Diagnosis == "No")
  })
  
  #Data used for the two sample t-test, filtered by the lifestyle factor input
  #for Alzheimer's subgroup.
  FactorbyDiagYes <- reactive({
    filteredData() %>% select(Diagnosis, input$factor) %>% filter(Diagnosis == "Yes")
  })
  
  ##############################################################################
  # Plots tab
  ##############################################################################
  
  ## Plot 1 - boxplot of lifestyle factor by Diagnosis
  output$plot1 <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    
    # Big N for title and small n for axis label
    N <- nrow(filteredData())
    n <- table(filteredData()$Diagnosis)
    
    # using setNames() to tie each label to its group
    x_labels <- setNames(paste0(names(n), "\n(n = ", n, ")"), names(n))
    
    ggplot(filteredData(),
           aes(x = Diagnosis, y = .data[[input$factor]], fill = Diagnosis)) +
      geom_boxplot() +
      scale_fill_manual(values = diag_colors) +
      scale_x_discrete(labels = x_labels) +
      labs(
        title = paste0(factor_label, " by Alzheimer's Diagnosis (N = ", N, ")"),
        x = "Alzheimer's Diagnosis",
        y = factor_label
      ) +
      plot_theme +
      theme(legend.position = "none")
  })
  
  ## Plot 2 - scatterplot of lifestyle factor vs assessment, by Diagnosis
  ## including linear trend line, R^2 and p-value
  output$scatterplot <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    assessment_label <- names(assessment_choices)[assessment_choices == input$assessment]
    N <- nrow(filteredData())
    
    ggplot(filteredData(), aes(x = .data[[input$factor]], y = .data[[input$assessment]], color = Diagnosis)) +
      geom_point() +
      geom_smooth(method = "lm",
                  se = FALSE,
                  color = "#3E3F3A") +
      scale_color_manual(values = diag_colors) +
      #using ggpubr stat_cor() to label R^2 and p-value on each panel
      stat_cor(aes(label = paste(
        after_stat(rr.label), after_stat(p.label), sep = "~`,`~"
      )), label.y = -0.6) +
      facet_wrap( ~ Diagnosis) + #one panel per group
      labs(
        title = paste0(assessment_label, " Score by ", factor_label, " and Diagnosis (N = ", N, ")"),
        x = factor_label,
        y = assessment_label
      ) +
      plot_theme +
      theme(legend.position = "none")
  })
  
  ## Plot 3 - bar chart of Alzheimer's rate by quartile
  output$barplot <- renderPlot({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    
    # splitting the factor into quartiles, then calculate count and % Alzheimer's
    barplot_data <- filteredData() %>%
      mutate(Quartile = factor(
        ntile(.data[[input$factor]], 4),
        levels = 1:4,
        labels = c("Q1", "Q2", "Q3", "Q4")
      )) %>%
      group_by(Quartile) %>%
      summarise(n = n(),
                pct_alz = 100 * mean(Diagnosis == "Yes"))
    
    #Big N for title and small n for labels
    N <- sum(barplot_data$n)
    x_labels <- setNames(
      paste0(barplot_data$Quartile, "\n(n = ", barplot_data$n, ")"),
      barplot_data$Quartile
    )
    
    ggplot(barplot_data, aes(x = Quartile, y = pct_alz)) +
      geom_col(fill = diag_colors["Yes"]) +
      scale_x_discrete(labels = x_labels) +
      labs(
        title = paste0("% with Alzheimer's by ", factor_label, " Quartile (N = ", N, ")"),
        x = paste0(factor_label, " Quartile"),
        y = "% with Alzheimer's"
      ) +
      plot_theme
  })
  
  ##############################################################################
  # Summary Statistics tab
  ##############################################################################
  
  ## Summary 1 - lifestyle factor by Diagnosis
  ## creating title to change dynamically with selected lifestyle factor
  output$summary1Title <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0(factor_label, " by Alzheimer's Diagnosis")
  })
  
  ## Descriptive statistics for the selected lifestyle factor for each diagnosis group
  output$summary1 <- renderTable({
    filteredData() %>%
      group_by(Diagnosis) %>%
      summarise(
        n = n(),
        Mean = mean(.data[[input$factor]], na.rm = TRUE),
        SD = sd(.data[[input$factor]], na.rm = TRUE),
        Median = median(.data[[input$factor]], na.rm = TRUE),
        Min = min(.data[[input$factor]], na.rm = TRUE),
        Max = max(.data[[input$factor]], na.rm = TRUE)
      ) %>%
      # relabeling rows in table output
      mutate(Diagnosis = ifelse(Diagnosis == "Yes", "Alzheimer's", "No Alzheimer's"))
  }, striped = FALSE, hover = TRUE, align = "c", digits = 2, width = "100%")
  
  ## Summary 2 - Alzheimer's rate by quartile for factor
  ## creating title to change dynamically with selected lifestyle factor
  output$summary2Title <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0("Alzheimer's Rate by ", factor_label, " Quartile")
  })
  
  # range, number of patients, and Alz % per quartile for selected lifestyle factor
  output$summary2 <- renderTable({
    filteredData() %>%
      mutate(Quartile = factor(
        ntile(.data[[input$factor]], 4),
        levels = 1:4,
        labels = c("Q1", "Q2", "Q3", "Q4")
      )) %>%
      group_by(Quartile) %>%
      summarise(
        Range = paste0(round(min(.data[[input$factor]]), 1), "-", round(max(.data[[input$factor]]), 1)),
        N = n(),
        "Alzheimer's (n)" = sum(Diagnosis == "Yes"),
        "% Alzheimer's" = paste0(round(100 * mean(
          Diagnosis == "Yes"
        ), 1), "%")
      )
  }, striped = FALSE, hover = TRUE, align = "c", digits = 2, width = "100%")
  
  ##############################################################################
  # Statistical Test tab
  ##############################################################################
  
  ## Test 1 - two sample Welch t-test of lifestyle factor by diagnosis
  
  ## Test 1 - description of test
  output$ttestdescription <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0(
      "The following two-sample t-test assesses whether there is a significant difference in the mean ",
      factor_label, " between those with and without Alzheimer's (alternative = two-sided, alpha = 0.05, equal variance = FALSE)." )
  })
  
  ## Test 1 - description of test assumptions behind test
  output$ttestdescription2 <- renderText({
    n_no <- length(FactorbyDiagNo()[[input$factor]])
    n_yes <- length(FactorbyDiagYes()[[input$factor]])
    paste0("Group sizes are n = ", n_no, " (No Alzheimer's) and n = ", n_yes,
      " (Alzheimer's) so the Central Limit Theorem applies (n > 30) and the sample means are approximately normal. Welch's t-test is used so equal variance is not assumed.")
  })
  
  ## Test 1 - two sided Welch two sample t-test, assuming unequal variance and alpha = 0.05
  ## creating a reactive so results table and line are in one calculation
  ttest_factors <- reactive({
    t.test(
      FactorbyDiagNo()[[input$factor]],
      FactorbyDiagYes()[[input$factor]],
      alternative = "two.sided",
      var.equal = FALSE,
      conf.level = .95
    )
  })
  
  ## Calculating Cohen's d (effect size) as modeled in BHDS2000: |difference of means|/pooled sd
  ## cohen.d for effsize library gives using Cohens 1988 thresholds, also from BHDS2000
  ## < 0.2 = negligible, < 0.5 = small, < 0.8 = medium, >= 0.8 = large
  cohen_d_factor <- reactive({
    cohen.d(FactorbyDiagNo()[[input$factor]], FactorbyDiagYes()[[input$factor]])
  })
  
  ## Test 1 results presented in table; including means, 95% CI, effect size, 
  ## test statistics
  output$ttest <- renderTable({
    t <- ttest_factors()
    d <- cohen_d_factor()
    
    data.frame(
      "Mean (No Alzheimer's Diagnosis)" = round(t$estimate[1], 2),
      "Mean (Alzheimer's Diagnosis)" = round(t$estimate[2], 2),
      "Difference (No - Yes)" = round(t$estimate[1] - t$estimate[2], 2),
      "95% CI" = paste0("(", round(t$conf.int[1], 2), ", ", round(t$conf.int[2], 2), ")"),
      "Cohen's d" = as.character(round(abs(d$estimate), 2)),
      "Effect size" = as.character(d$magnitude),
      "t" = as.character(round(t$statistic, 3)),
      "df" = as.character(round(t$parameter, 1)),
      "p-value" = as.character(signif(t$p.value, 3)),
      check.names = FALSE
    )
  }, striped = FALSE, hover = TRUE, align = "c", width = "100%")
  
  ## Plain language explanation of Test 1
  ## dynamically reporting if the result is significant or not and highlighting
  ## the effect size for interpretation
  output$ttestResult <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    p <- ttest_factors()$p.value
    d <- cohen_d_factor()
    
    if (p < 0.05) {
      paste0("Result: Significant Difference in Mean ", factor_label,
        " between patients with and without Alzheimer's Diagnosis (p = ", signif(p, 3),
        "); the effect size of this finding is ", as.character(d$magnitude), " (d = ",
        round(abs(d$estimate), 2), ").")
    } else {
      paste0("Result: No Significant Difference in Mean ", factor_label,
        " between patients with and without Alzheimer's Diagnosis (p = ", signif(p, 3), ").")
    }
  })
  
  ## Test 2 - Chi-square test of Diagnosis across quartiles for lifestyle factor
  
  ## Test 2 - description of test
  output$chisqdescription <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    paste0("The following Chi-square Test assesses whether a significant difference exists 
            between the observed and expected counts for those with and without Alzheimer's across ",
            factor_label, " quartiles (Q1 = lowest ", factor_label, ", Q4 = highest ", factor_label, ").")
  })
  
  ## Test 2 - assumptions, every cell count expected to be >= 5
  output$chisqdescription2 <- renderText({
    min_expected <- min(chisq_data()$expected)
    paste0("Chi-squared assumes that all expected counts are at least 5. Here, the 
           smallest expected count is ", round(min_expected, 1), " so conditions are ",
      ifelse(min_expected >= 5, "met.", "not met and interpretations may not be reliable.")
    )
  })
  
  ## highlighting for viewer that high BMI is not good, like the other factors
  ## only showing if BMI is selected
  output$bminote <- renderText({
    if (input$factor == "BMI") {
      "Note: unlike the other lifestyle factors, a healthy BMI typically falls in the middle of the range, rather than higher or lower being healthier."
    } else {
      ""
    }
  })
  
  ## Test 2 - observed counts with and without Alzheimer's in each quartile
  contingency_table <- reactive ({
    filteredData() %>%
      mutate(Quartile = factor(
        ntile(.data[[input$factor]], 4),
        levels = 1:4,
        labels = c("Q1", "Q2", "Q3", "Q4")
      )) %>%
      group_by(Quartile) %>%
      summarise(
        "Alzheimer's (n)" = sum(Diagnosis == "Yes"),
        "non-Alzheimer's (n)" = sum(Diagnosis == "No"),
        Total = n()
      )
  })
  
  output$contingency <- renderTable ({
    contingency_table()
  }, striped = FALSE, hover = TRUE, align = "c", width = "100%")
  
  ## Test 2 - Chi-square test table of quartile by diagnosis
  ## stored as reactive so results table, assumptions checking, effect size, and 
  ## result line all share one calculation
  chisq_data <- reactive({
    df <- filteredData() %>%
      mutate(Quartile = ntile(.data[[input$factor]], 4))
    chisq.test(table(df$Quartile, df$Diagnosis))
  })
  
  ## Test 2 - using Cramér's V for effect size with Cohen's 1988 thresholds (same as
  ## for Cohen's d effect size on t-test)
  cramers_v_factor <- reactive({
    v <- cramers_v(chisq_data()$observed, adjust = FALSE)$Cramers_v
    list(v = v,
         magnitude = as.character(interpret_cramers_v(v, rules = "cohen1988")))
  })
  
  ## Test 2 - results table with chi-sq statistic, df, p-value, effect size
  output$chisquare <- renderTable({
    c <- chisq_data()
    v <- cramers_v_factor()
    data.frame(
      "Chi-square (X²)" = round(c$statistic, 3),
      "df" = as.character(c$parameter),
      "p-value" = as.character(signif(c$p.value, 3)),
      "Cramér's V" = as.character(round(v$v, 3)),
      "Effect size" = v$magnitude,
      check.names = FALSE
    )
  }, striped = FALSE, hover = TRUE, align = "c", width = "100%")

  ## Plain language explanation of Test 2
  ## dynamically reporting if the result is significant or not and highlighting
  ## the effect size for interpretation
  output$chisqResult <- renderText({
    factor_label <- names(lifestyle_choices)[lifestyle_choices == input$factor]
    p <- chisq_data()$p.value
    v <- cramers_v_factor()
    
    if (p < 0.05) {
      paste0("Result: Significant Difference in rate of Alzheimer's across ",
        factor_label," Quartiles (p = ", signif(p, 3), "); the effect size of this finding is ",
        v$magnitude, " (V = ", round(v$v, 3), ").")
    } else {
      paste0("Result: No Significant Difference in rate of Alzheimer's across ",
        factor_label, " Quartiles (p = ", signif(p, 3), ").")
    }
  })
  
  ##############################################################################
  # Data viewing tab
  ##############################################################################
  
  ## table of original data filtered by current sidebar panel selections, with
  ## search and sort, 10 rows per page
  output$dataTable <- renderDT({
    filteredData()
  }, options = list(pageLength = 10))
  
  ## Download button - saves the filtered data as a csv
  ## using row.names = FALSE to leave out column of observation numbers
  output$downloadData <- downloadHandler(
    filename = function() {
      "filtered_alzheimers_data.csv"
    },
    content = function(file) {
      write.csv(filteredData(), file, row.names = FALSE)
    }
  )
}

################################################################################
# Run the app
################################################################################
shinyApp(ui = ui, server = server)
