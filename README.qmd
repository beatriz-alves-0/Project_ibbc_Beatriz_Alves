---
title: "README - IBBC Scripts"
subtitle: "Beatriz Alves"
date: "2026-12-02"
format:
  html:
    embed-resources: true
    toc: true
    toc-location: left
    toc-depth: 3
    number-sections: false
    code-fold: true
    theme: cosmo
execute:
  echo: true
  eval: false
  warning: false
  message: false
editor: 
  markdown: 
    wrap: 72
---

## Introduction

These scripts provide a pipeline to process paired-end and single-end fastQ samples, within a reproducible and portable way to other datasets with minimal changes.

Specifically, these scripts run paired-end and single-end fastQ data to perform the cleaning and the quality control of the data. It performs fastqc, multiqc, trimmomatic and fastP.

These are the contents of this project:

| File | What it is |
|------------------------|------------------------------------------------|
| `script1_BA.sh` | creates the directories structure for data analysis in the user area |
| `script2_BA.sh` | performs the quality control and trimming of the data |
| `README.qmd` | this file |

## Running Script1

The first script (`script1_BA.sh`) creates a the project directory and all of the necessary sub-directories for data analysis. Before running the script, the variables **working_directory** and **project** (lines 2 and 3) should be changed to your path and to the name of your project respectively.

To run the first script while also creating a log file (`execution.log`) where all proceedings will be recorded, the following command can be used:

``` bash
bash script1_BA.sh 2>&1 | tee -a execution.log
```

After running the first script, the directory `[working_directory]/[project]` will be created (`/home/fc68166/project=Project_ibbc_Beatriz_Alves`, if the names of the variables were not changed).

The created directory will have all necessary sub-directories inside: `01_raw_data`, `02_data_analysis` (inside are `01_reports_fastqc` and `02_reports_multiqc`) and `03_trimmed_data`.

## Setup for Script2

After running the first script (`script1_BA.sh`), there are still a few requirements that need to be checked in order to run the second script (`script2_BA.sh`).

#### Variable Names and Environment

The second script will use the working directory that was created by the first script. Therefore, if the name of the variables **working_directory** and **project** were changed in the first script, they should be changed in the second script as well (lines 8 and 9).

Additionally, the script will need to use an environment where the tools: fastQC, multiQC, fastP and trimmomatic are installed. By default, the script will use an environment called `tools_qc`.

You need to make sure that you all of these tools are installed in an environment called `tools_qc` for the script to run correctly. You can also change the name of the variable **environment**, in the line 10 of the second script, to the name of the environment where the tools are installed.

#### Check the Names and Location of Raw Data Files

Before running the second script, the raw data in which you want to perform the quality control and trimming on should be moved to the directory `01_raw_data`. This can be done by modifying and using the following command in the terminal, for example:

``` bash
rsync [path]/*.fastq.gz Project_ibbc_Beatriz_Alves/01_raw_data/
```

It is also very important that all file names follow this convention:

- For PE data: `samplename_R1.fastq.gz` and `samplename_R2.fastq.gz`

- For SE data: `samplename.fastq.gz`

If this convention is not already followed, the names of the samples should be changed to fit this. Otherwise, if the samples do not follow the name convention and/or are not put inside the directory `01_raw_data`, the script will not work properly (or not work at all)!

After making sure that all of these requirements are met, you can run the second script!

## Running Script2

This command runs the second script and appends to the log file the next proceedings:

``` bash
bash script2_BA.sh 2>&1 | tee -a execution.log
```

#### PE or SE

Upon running the script, the program will ask you if the data is paired-end or single-end, and you should answer by typing either **PE** for paired-end or **SE** for single-end. Your input should be capitalized.

The program will print all of your samples in the console, and the number of samples. For example, for two samples of paired-end data, the first line will have all R1 samples in order, and the second line will have all R2 samples in order. Samples should be in the same order in both lines (for paired-end data) and it will be printed something like this:

```
[sample1]_R1 [sample2]_R1 [sample3]_R1 [sample4]_R1
[sample1]_R2 [sample2]_R2 [sample3]_R2 [sample4]_R2
 
Number of samples: 4
```

#### Checking the Reports

The program will run fastQC and multiQC analysis on the sample files and once it is finished, it will print "The fastQC and multiQC reports are ready in folders..." followed by the sub-directories where their reports are stored. At this point, you can check the reports in the directories that are indicated and decide if the data needs to be trimmed or not.

The script was made to be run only once and so, until you decide that the data is prepared for downstream analysis and does not need to be trimmed again, **the script should not be interrupted**. You can check the generated reports without interrupting the running of the script by opening another terminal window or checking the files in Rstudio server, for example.

#### Proceed with Trimming

The program will ask you if you want to proceed with the trimming, and you should answer by typing either **YES** if you want to continue trimming or **NO** to stop the program. If there is at least one sample you want to trim, you should answer **YES**. Your input should be capitalized.

#### Trimmomatic or FastP

If you typed **YES** to "Proceed with the trimming? (YES or NO)", for the first time, the program will ask you if you want to perform the trimming with Trimmomatic or with FastP. There will be other instances where you will be asked if you want to proceed with the trimming, but the choice of which tool to use will only be given once, the first time you answer **YES** to the question.

When asked "Use Trimmomatic or FastP? (TRIM or FP)", you should answer by typing either **TRIM** if you want to trim your data with Trimmomatic or **FP** if you want to trim your data with FastP. Your input should be capitalized.

#### Trim All Samples

Independently of your answer, the program will then ask you if you want to perform the trimming for every sample. If you answer **NO**, the program will then ask you if you want to perform the trimming, for each sample. This is done in case you want to trim some data but do not want to trim the other data or in case you think some samples need a different trim that the others received, which is often the case. You should answer by typing either **YES** if you want to trim the indicated sample or **NO** if you do not think is necessary (your input should be capitalized). If your answer is **NO**, the program will skip to the next sample and ask you the same question, until you say **YES**.

#### Specifying the options

When your answer to "Trim \[sample\]? (YES or NO)" is **YES**, the program will show you an example of a Trimmomatic/FastP command for your type of data, as well as a list of options you can use for the specific tool you chose. The program will ask you to "Specify the options in a single line:" and this is for you to write the options you wish to use.

The list of options shown by the program is only a small demonstration of the available options. In actuality, you can use any option that is supported by Trimmomatic/FastP and therefore, it is recommended to check the Trimmomatic Manual and the FastP Manual for every supported option you might want to use.

Your answer should contain only the options with the correct syntax for the chosen tool. You do not need to (and should not) write the names of the inputs and output files, as that is already automatically accounted for inside the script, and can lead to errors when running the Trimmomatic/FastP commands.

If you chose Trimmomatic, you can write, for example:

``` bash
ILLUMINACLIP:/home/fc68166/miniconda3/envs/tools_qc/share/trimmomatic-0.41-0/adapters/TruSeq3-PE-2.fa:2:35:10 LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 HEADCROP:10 MINLEN:50 
```

And if you chose FastP, you can write, for example:

``` bash
-g --dup_calc_accuracy 6 -D --detect_adapter_for_pe  -l 50
```

If for some reason you want to change parameters such as the number of threads being used or the base quality encoding, you have to change it directly on the script, in the trimmomatic and fastp commands.

#### Continuing the Loop

The program will run either Trimmomatic or FastP with the options you provided and once it finishes running for all samples (while still asking for your input in each sample), it will tell you the directory where the trimmed data was generated.

Automatically, the program will start running fastQC only on the newly trimmed samples, and multiQC on all fastQC reports. Once it is finished, it will print "The fastQC and multiQC reports are ready in folders..." followed by the sub-directories where their reports are stored.

Again, this is the point where you can check the new reports again in the directories that are indicated and decide if the data needs to be trimmed again or not. The program will loop itself until you answer **NO** to the question "Proceed with the trimming? (YES or NO)".

## Clarifications

- Since the user can choose to use one trimming tool or the other, the directories in which the trimmed data is stored are created while the script is running and not in the beginning. The folders `03_trimmed_data/01_trimmomatic` contain data trimmed with Trimmomatic, while the folders `03_trimmed_data/02_fastp` contain data trimmed with FastP.

- The script `script2_BA.sh` works with a cycle system. One cycle corresponds to one trimming step (running Trimmomatic or FastP on the desired samples) and one quality control step (analysis with fastQC and multiQC). This is done to facilitate the correspondence of the trimmed data to their reports in the folder structure. For example, the trimmed files in the folder `03_trimmed_data/01_trimmomatic/2` have their respective fastQC reports in the folder `02_data_analysis/01_fastqc_reports/2` - they correspond to cycle 2.

- Since the first cycle (cicle 0) starts with the the fastQC and multiQC analysis of the raw data, there are no sub-directories `03_trimmed_data/01_trimmomatic/0` or `03_trimmed_data/01_fastp/0`. The reports that are generated inside the sub-directories `02_data_analysis/01_fastqc_reports/0` and `02_data_analysis/01_multiqc_reports/0` correspond to the raw data inside the directory `01_raw_data`. For every other cycle, there is a correspondence of numbers between the respective sub-directories.

- By default, the trimming tools (Trimmomatic or FastP) will always use the raw files from the directory `01_raw_data` as their input, and not the last trimmed files.

- Although the multiQC reports are stored apart from the fastQC reports (in the `02_data_analysis/01_multiqc_reports` folder) and in separate folders for every cycle of Trimming-QualityControl, by default, multiQC will analyse every fastQC report generated since the beggining, and not only the ones that were generated before. This is done to facilitate the comparison between all of the different trimmed files as well as the raw data, and to not just compare the trimmed samples with each other.

## Explaining the Directories

More (or less) directories can be created depending on the number of trimmings and quality control analysis performed:

| Directory | What it is |
|----------------------------------------|---------------------------------------|
| `01_raw_data` | contains all raw data (fastq.gz files) |
| `02_data_analysis` | contains all fastqc and multiqc report sub-directories |
| `02_data_analysis/01_fastqc_reports` | contains all fastqc report sub-directories |
| `02_data_analysis/01_fastqc_reports/0` | contains the fastqc reports of the raw data (html and zip files) |
| `02_data_analysis/01_fastqc_reports/1` | contains the fastqc reports of the first trimmed data (html and zip files) |
| `02_data_analysis/02_multiqc_reports` | contains all multiqc report sub-directories |
| `02_data_analysis/02_multiqc_reports/0` | contains the multiqc reports of the raw data (html file and multiqc_data folder) |
| `02_data_analysis/02_multiqc_reports/1` | contains the multiqc reports of the first trimmed data (html file and multiqc_data folder) |
| `03_trimmed_data` | contains all trimmed data sub-directories |
| `03_trimmed_data/01_trimmomatic` | contains all the sub-directories of data trimmed with Trimmomatic |
| `03_trimmed_data/01_trimmomatic/1` | contains the first trimmed data with Trimmomatic (fastq.gz files) |
| `03_trimmed_data/02_fastp` | contains all the sub-directories of data trimmed with FastP |
| `03_trimmed_data/02_fastp/1` | contains the first trimmed data with FastP (fastq.gz files) |
| `04_scripts` | created to store the scripts and the README files |
