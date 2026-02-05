# Pollution & Health SQL Project

## Context
This project analyzes air pollution (PM2.5) and respiratory mortality using OWID and WHO datasets.

## Datasets
- **OWID Air Pollution**  
- **WHO Mortality** – The mortality dataset did not contain ISO codes, so country codes were mapped from the air_pollution dataset using country names.  
- **Countries table** – created to store country codes and names, used as a reference for foreign keys.  

## Objectives
- Analyze PM2.5 levels by country.  
- Compare pollution and mortality rates.  
- Identify trends over time.  

## Tools
- MySQL  
- DbGate  
- SQL (joins, window functions, subqueries, aggregations)  

## Key Analyses
- Most polluted countries and those with the highest mortality rate.  
- Temporal evolution of PM2.5 and mortality.  
- Correlation between PM2.5 exposure and mortality rate.  
- Countries with the largest decrease in mortality and pollution exposure.  

## Project Structure
