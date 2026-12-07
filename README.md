# STAT107_Team11Repository_RProjectMedicine

This GitHub repo is for Team 11's STAT107 R project. Team members are Ethan Ballada, Nitesh Kanathala and Muhammad Cheema.

[GitHub Usernames]

| Ethan Ballada is 'vexikyte'
| Muhammad Cheema is 'mcheema2003'
| Nitesh Kanathala is 'knit715'

## Project Question

| During the 2009-2010 NHANES survey cycle, among participants from ages 20-69, is reported prolonged pain or stiffness associated with differences observed in spinal mobility measurements?
| If inconclusive, as a counter-consideration, do demographic variables hold associative significant with differences observed in spinal mobility measurements?

## Files

| File | Role |

| DATASETS
| `data/ARQ_F.xpt` | NHANES 2009-2010 arthritis questionnaire |
| `data/ARX_F.xpt` | NHANES 2009-2010 arthritis body measures (spinal exam) |
| `data/DEMO_F.xpt` | NHANES 2009-2010 demographics and survey design variables |
| `data/BMX_F.xpt` | NHANES 2009-2010 body measures (height, weight, BMI) |

| PACKAGES
| `00_requirements.R` | Installs and loads the required packages |

| FUNCTIONS
| `01_funct_DataIntegration.R` | Function for merging the datasets |
| `02_funct_DataCleaning.R` | Functions for cleaning the data |
| `03_funct_EDA.R` | Functions for EDA, including grouping participants, calculating summary statistics, and generating visualizations |
| `04_funct_DemographicAnalysis.R` | Functions for demographic plots, regression comparisons, cross-validation, and sensitivity checks |
| `05_funct_SymptomAnalysis.R` | Functions for the symptom description analysis, like the inflammatory back pain signs, symptom plots, and regression tests |
| `06_funct_RegionalAnalysis.R` | Functions for the reported regional analysis, with diagostic and reference functions |
| `07_funct_DemographicEDA.R` | Functions for assisting with demographic EDA (Some extensions were done later, so it's #7.) |

| CLEANING
| `11_DataCleaning.Rmd` | Merges and cleans the data, then creates `12_DataSaving.RData` |
| `11_DataCleaning.html` | Knitted output of the data cleaning steps and checks |

| CLEANED DATA
| `12_DataSaving.RData` | Saved cleaned data, used by all later files |

| EDA
| `20_DemographicEDA.Rmd` | Preliminary analysis of demographic explanatory value for spinal mobility measurements, in an effort to examine if an assumed confounding variable may have explanatory power. A potential counter-argument or additional lens to observe the research question.
| `21_RegionalEDA.Rmd` | Preliminary analysis of reported pain region data and spinal mobility measurements, seeing if participants that had reported only one region of pain had differing expectations from broader measurement distributions.
| `22_SymptomEDA.Rmd` | EDA of the symptom description questions (morning stiffness, pain with rest and exercise, waking up at night) and the inflammatory back pain grouping, then creates `23_SymptomData.RData` |
| `23_SymptomData.RData` | Saved symptom data, used by `32_SymptomAnalysis.Rmd` |

| ANALYSIS: DEMOGRAPHIC
| `30_DemographicAnalysis.Rmd` | Demographic and symptom-screening model comparisons, diagnostic plots, and sensitivity analyses |
| `30_DemographicAnalysis.pdf` | Knitted version of `30_DemographicAnalysis.Rmd` - Demographic and symptom-screening model comparisons, diagnostic plots, and sensitivity analyses |

| ANALYSIS: REGIONAL
| `31_RegionalAnalysis.Rmd` | A markdown featuring multiple linear regression, Spearman correlation and ANOVA, as well as assumptive checks for regional analysis.
| `31_RegionalAnalysis.pdf` | Knitted document of the `31_Regional_Analysis.Rmd` markdown file |

| ANALYSIS: SYMPTOM
| `32_SymptomAnalysis.Rmd` | Regression tests of whether the symptom descriptions are related to spinal mobility after accounting for age, sex and BMI |
| `32_SymptomAnalysis.pdf` | Knitted document of the `32_Symptom_Analysis.Rmd` markdown file |

| FINAL REPORT
| `FinalReport.Rmd` | The written project report, using the cleaned data and EDA functions to create its tables and figures |
| `FinalReport.pdf` | Knitted PDF of the final report |
Note: If some visuals appear small, zoom in. They should render their resolution.

## How to Reproduce

1. Open `STAT107_Team11Repository_RProjectMedicine.Rproj` in RStudio, so the working directory is set to the repo folder.
2. Knit `11_DataCleaning.Rmd`. This installs and loads the packages, merges and cleans the four datasets, and creates `12_DataSaving.RData`.
3. Knit `21_DataVisualization.Rmd` to produce the spinal mobility comparisons between anatomic-region and demographic groups.
4. Knit `30_DemographicAnalysis.Rmd` to reproduce the demographic model comparisons, validation, and follow-up analyses.
5. Knit `21_SymptomAnalysis.Rmd` to reproduce the symptom description EDA and analysis.
6. Knit `FinalReport.Rmd` to produce `FinalReport.pdf`. Knitting to PDF requires LaTeX. If it is not installed, run `install.packages("tinytex")` and then `tinytex::install_tinytex()` in the Console first.