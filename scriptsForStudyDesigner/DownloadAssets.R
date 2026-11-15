################################################################################
# INSTRUCTIONS: This script assumes you have cohorts you would like to use in an
# ATLAS instance. Please note you will need to update the baseUrl to match
# the settings for your enviroment. You will also want to change the 
# CohortGenerator::saveCohortDefinitionSet() function call arguments to identify
# a folder to store your cohorts. This code will store the cohorts in 
# "inst/sampleStudy" as part of the template for reference. You should store
# your settings in the root of the "inst" folder and consider removing the 
# "inst/sampleStudy" resources when you are ready to release your study.
# 
# See the Download cohorts section
# of the UsingThisTemplate.md for more details.
# ##############################################################################

source("scriptsForStudyDesigner/WebApiHelperFunctions.R")
library(dplyr)
config <- config::get()
authWebApi(authMethod = "none")

# Define the cohorts that you'd like to download for use in this 
# study. Here is how the cohortsToDownload tribble is organized
#  - atlasCohortId: must match the ATLAS cohort identifier
#  - cohortId: a custom cohort ID or set to NA to use the ATLAS cohort identifier
#  - cohortName: a custom cohort name or set to NA to the ATLAS cohort name
#  - setup: semicolon-separated roles used by CreateStrategusAnalysisSpecifications.R:
#      target, characterization, diagnostics_mvp, diagnostics_stretch, diagnostics_extra
cohortsToDownload <- tibble::tribble(
  ~atlasCohortId, ~cohortId, ~cohortName, ~setup,
  # The study cohorts. Cohort IDs are grouped by phenotype: 1xx Autism, 2xx Asthma,
  # 3xx Epilepsy, 4xx COPD, 5xx Diabetes, 6xx Hypertension. These must stay in step with inst/Cohorts.csv, which
  # this script regenerates.
  1798688, 1, "Fiscal year cohort with 365 days prior observation", "target",
  1798701, 2, "Fiscal year cohort with 1095 days prior observation", "target",
  # Autism cohorts
  1798715, 101, "Autism_ccd", "characterization",
  1798717, 102, "Autism_svH", "characterization;diagnostics_stretch",
  1798806, 103, "Autism_incRett", "diagnostics_mvp",
  #Asthma cohorts
  1798629, 201, "Asthma_ccd", "characterization",
  1798708, 202, "Asthma_svH", "characterization;diagnostics_stretch",
  1798800, 203, "Asthma_incEIB", "diagnostics_mvp",
  # Epilepsy cohorts
  1798718, 301, "Epilepsy_ccd", "characterization",
  1798720, 302, "Epilepsy_svH", "characterization;diagnostics_stretch",
  1798805, 303, "Epilepsy_incStatus", "diagnostics_mvp",  
  1798803, 304, "Epilepsy_incSeizureTypeHospital", "diagnostics_extra",
  1798804, 305, "Epilepsy_incSeizureDisorder", "diagnostics_extra",
  # COPD cohorts
  1798709, 401, "COPD_ccd", "characterization",
  1798711, 402, "COPD_svH", "characterization;diagnostics_stretch",
  1798801, 403, "COPD_incChronicBronchitis", "diagnostics_mvp",
  1798802, 404, "COPD_incEmphysematousBronchitis", "diagnostics_extra",
  # Diabetes cohorts
  1798625, 501, "Diabetes_nonOB_ccd", "characterization",
  1798759, 502, "Diabetes_nonOB_ccdr", "characterization",
  1798626, 503, "Diabetes_nonOB_svDM", "characterization",
  1798760, 504, "Diabetes_nonOB_svDMr", "characterization",
  1798705, 505, "Diabetes_nonOB_svH", "characterization",
  # Hypertension cohorts
  1798627, 601, "Hypertension_nonOB_ccd", "characterization",
  1798761, 602, "Hypertension_nonOB_ccdr", "characterization",
  1798628, 603, "Hypertension_nonOB_svDM", "characterization",
  1798762, 604, "Hypertension_nonOB_svDMr", "characterization",
  1798707, 605, "Hypertension_nonOB_svH", "characterization"
)

downloadCohortDefinitionSet(
  config = config,
  cohortsToDownload = cohortsToDownload |> dplyr::select(-setup)
)

# Record which setup(s) each cohort belongs to. The cohort ID falls back to
# the ATLAS ID when no custom ID is given.
cohortSetups <- cohortsToDownload |>
  dplyr::mutate(cohortId = dplyr::coalesce(cohortId, atlasCohortId)) |>
  dplyr::select(cohortId, cohortName, setup)
write.csv(
  cohortSetups,
  file.path(config$projectRootFolder, "inst", "CohortSetups.csv"),
  row.names = FALSE
)
	

