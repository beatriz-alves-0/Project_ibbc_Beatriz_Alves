#!/bin/bash

working_directory='/home/fc68166'  # adjust to your path
project=Project_ibbc_Beatriz_Alves   # the name of your project

# if the project directory already exists
if [ -d "$working_directory/$project" ]; then
  echo "The directory $project already exits."

# if the project directory does not exist yet       
else
  # creates subdirectories
  mkdir $working_directory/$project
  mkdir $working_directory/$project/01_raw_data
  mkdir $working_directory/$project/02_data_analysis
  mkdir $working_directory/$project/02_data_analysis/01_reports_fastqc
  mkdir $working_directory/$project/02_data_analysis/02_reports_multiqc
  mkdir $working_directory/$project/03_trimmed_data
  mkdir $working_directory/$project/04_scripts
  echo "The directory $project and all its subdirectories are created."
fi

echo "Move your raw data to $working_dir/$project/01_raw_data."