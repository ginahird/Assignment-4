################################################################################
# BHDS 2010 - Assignment 4: Shiny App
# Gina Hird & Josue Hernandez
################################################################################

# Load Packages
library(shiny)
library(ggplot)
library(dplyr)

# Load Data
# Kaggle: Alzheimer's Disease Dataset
# https://www.kaggle.com/datasets/rabieelkharoua/alzheimers-disease-dataset
alz <- read.csv("alzheimers_disease_data.csv", header = TRUE)
