# BHDS 2010 - Fall 2026 - Assignment 4
README for Assignment4

December 13th, 2026

**Members:**
Gina Hird & Josue Hernandez

**Repository:**
https://github.com/ginahird/Assignment-4.git

**Live Application:**
https://ghird.shinyapps.io/Assignment-4/

## Project Purpose:
The purpose of Assignment 4 was to create a Shiny application with a specific goal.
Our application, the Alzheimer's Disease Data Explorer, was a Shiny application
built to explore the association between a selected lifestyle factor and the rate of 
Alzheimer's Disease, reporting statistical significance and effect size.
The application was meant to be intuitive and easy to use, with simple dropdowns, 
clear tabs, and plain-language interpretations. The structure of the application
is robust and could be easily modified to work with a different input dataset.

## Direct Objective of the Data:
**Research Question:**
Do adults who live a "healthier" lifestyle have a lower rate of Alzheimer's disease?

The Alzheimer’s Disease Dataset from Kaggle contains synthetic data regarding 
demographic information, lifestyle factors, medical history, clinical measurements, 
cognitive and functional assessments, symptoms, and Alzheimer’s disease diagnosis 
for 2,149 patients. Our objective was to utilize this data set to construct a 
Shiny application that could present the data and underlying trends using various
plots, summary statistics, and statistical tests, focusing on whether the 
lifestyle factors of physical activity, diet quality, sleep quality, and/or BMI 
are associated with Alzheimer's diagnosis.


## Team Members and Roles:
**Gina Hird:**
      GitHub Repository Setup; About Page; Plot #1 (Boxplot); Plot #3 (Bar Plot);
      Summary Statistics; Theme; PDF Documentation; README Documentation; 
      Providing Feedback to Partner
      
**Josue Hernandez:**
      Identifying Dataset; Plot #2 (Faceted Scatter Plot); Statistical Tests; PDF 
      Documentation; README Documentation; Providing Feedback to Partner

## Raw Data Description:
The Alzheimer’s Disease dataset contains synthetic observations for each of the 
2,149 patients and 35 variables, with no missing values. Each patient has an 
associated patient ID and values for demographic details, lifestyle factors, 
medical history, clinical measurements, cognitive and functional assessments, 
symptoms, diagnosis information, and confidential information. The variables 
highlighted within the Shiny application include Age, Gender, Body Mass Index 
(BMI), Physical Activity, Diet Quality, Sleep Quality, MMSE, Functional Assessment,
and Diagnosis. Age was provided as numerical values ranging from 60 to 90. Gender 
was initially recorded as numerical values, where 0 represented Male and 1 
represented Female. We factored Gender to treat it as a categorical variable for
associated analyses with labels Male/Female. BMI, physical activity, diet quality,
and sleep quality were provided as numerical values ranging from 15 to 40 for BMI, 
0 to 10 hours per week for physical activity, score of 0-10 for diet quality, and 
a score of 4 to 10 for sleep quality. MMSE and functional assessment scores ranged 
from numerical values of 0 to 30 and 0 to 10, respectively, with lower scores 
indicating greater impairment. Diagnosis was also recorded as numerical values, 
where 0 indicated no Alzheimer’s diagnosis and 1 represented an Alzheimer’s diagnosis, 
and factored to treat it as a categorical variable with labels No/Yes. The raw data 
was used to set user inputs and create reactive expressions that enabled tailored 
outputs based on user-selected values.

Source: El Kharoua, R. (2024). Alzheimer’s Disease Dataset. Kaggle.
https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset  
File: alzheimers_disease_data.csv (available in repo)

## Instructions to Run the Code:
  1. In RStudio, go to File > New Project > Version Control > Git and paste
     the repository URL: https://github.com/ginahird/Assignment-4.git
  2. Confirm that alzheimers_disease_data.csv is in the main folder
  3. Ensure that the Assignment-4.R script opens; if it does not, open it from the
     Files pane in the bottom right
  4. Install any required packages; these packages include: shiny, ggplot2, dplyr,
     ggpubr, shinythemes, DT, effsize, effectsize.
  5. Click the green "Run App" button at the top of the screen, which will by 
     default run all code in the correct order and launch the application in a 
     new window.
  6. Alternatively, the application can be directly accessed without needing to clone 
     the repository via the link: https://ghird.shinyapps.io/Assignment-4/
  

## Version Control Workflow:
   1. Gina created the GitHub repository "Assignment-4"; the repository includes a
      .gitignore and README.md upon creation. Gina uploaded alzheimers_disease_data.csv
      and invited Josue as a collaborator, and created the project file
      Assignment-4.R. The rsconnect file was also uploaded after the project's 
      initial deployment.
   2. Both members cloned the repository to their respective RStudio.
   3. Both members created their respective branches for their sections of the 
      project. Gina created the branch ghird. Josue created the branch jhernandez. 
   4. After creating and pushing the main structure of an R Shiny application, both 
      members worked independently on their own branches, according to the division of 
      work outlined in the Roles section.
   5. Before beginning new work, each member pulled the latest changes into their
      branch using "git fetch origin", "git merge origin/main."
   6. Work was pushed from their independent branches through pull requests in small
      incremental pieces, for ease of review, traceability, and workflow.
   7. Completed work was merged into main once approved by the other partner.
      Final changes only modifying indentation and comments were automatically merged.

## Commit and Pull Request Protocol:
Each member committed their changes as they worked through their tasks and 
included descriptive, thoughtful messages. Each member added the other as a 
reviewer to their pull request to provide feedback and/or approval. Both members
were thoughtful in committing, pushing, and pulling changes so we did not run 
into any merge conflicts.

## Summary of Results:
When reviewing all patients (ages 60-90, Male + Female), only Sleep Quality 
resulted in a significant finding (t-test). Participants with Alzheimer's had a 
significantly lower mean sleep quality score and the rate of Alzheimer's declined
from the worse sleep quality to the better; however, the inclusion of the effect
size demonstrated that though these findings could be ruled "significant," their
very small effect size rendered them not meaningful. No other lifestyle factor
returned a significant finding of interest.

## Conclusions:
The application functions as intended and generally resembles our original mockup. 
The user is able to select one of several lifestyle factors and explore the association
of it with the rate of Alzheimer's disease. We did not find any meaningful evidence
that "healthier" lifestyle choices are associated with a lower rate of Alzheimer's 
disease. The sleep quality example provided an excellent demonstration for why 
effect size matters and why it is important to communicate context to the user.
It is important to take heed of the fact that this data is synthetic and
was generated for educational purposes; real-world data could result in different
findings. 
