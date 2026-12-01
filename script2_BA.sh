#!/bin/bash

echo "Starting the script"
echo " "

### Variables

working_directory='/home/fc68166'  # adjust to your path
project=Project_ibbc_Beatriz_Alves   # the name of your project
environment='tools_qc' # the name of the environment
path_to_raw_data='/home/fc68166/aula_tp5' # adjust to the path of the raw data

### Creating Functions

create_sample_arrays() {
  # for PE creates arrays for samples R1 and R2 (sample_names_R1, sample_names_R2)
  # for SE creates an array for all samples (sample_names)
  
  # samples/MD13_R1.fastq.gz -> MD13_R1 (keeps the R1/R2 for PE)
  # samples/MD13.fastq.gz -> MD13
  
  # at the same time, new arrays 'to_analyse' will be created with the path to the raw files
  # 'to_analyse' will be changed anytime files are trimmed and will be used to indicate 
  # which are the last trimmed files (the files that will be analysed with fastqc)
  # the files to analyse (run fastqc and multiqc) in cycle 0 are the raw files

  # if the data is pair-ended
  if [[ "$seq_mode" == "PE" ]]; then
    
    # creates an empty array for the sample names (PE)
    sample_names_R1=()
    sample_names_R2=()
    
    # creates an empty array for the samples to analyse (PE)
    to_analyse_R1=()
    to_analyse_R2=()

    for sample_path in 01_raw_data/*_R1.fastq.gz; do
      # removes the path and the extension '.fastq.gz'
      name=$(basename "$sample_path" .fastq.gz)
      # adds every sample name to the R1 array
      sample_names_R1+=("$name")
      # adds every raw sample path to the analyse R1 array
      to_analyse_R1+=("$sample_path")
    done
   
    for sample_path in 01_raw_data/*_R2.fastq.gz; do
      # removes the path and the extension '.fastq.gz'
      name=$(basename "$sample_path" .fastq.gz)
      # adds every sample name to the R2 array
      sample_names_R2+=("$name")
      # adds every raw sample path to the analyse R2 array
      to_analyse_R2+=("$sample_path")
    done
    
    # sorts the arrays
    mapfile -t sample_names_R1 < <(printf '%s\n' "${sample_names_R1[@]}" | sort -V)
    mapfile -t sample_names_R2 < <(printf '%s\n' "${sample_names_R2[@]}" | sort -V)
    
    # counts the number of samples and echoes all samples
    num_samples=${#to_analyse_R1[@]}
    echo "${sample_names_R1[@]}"
    echo "${sample_names_R2[@]}"
    
  # if the data is single-ended
  elif [[ "$seq_mode" == "SE" ]]; then
    
    # creates an empty array for the sample names (SE)
    # creates an empty array for the samples to analyse (SE)
    sample_names=()
    to_analyse=()
    
    for sample_path in 01_raw_data/*.fastq.gz; do
      # removes the path and the extension '.fastq.gz'
      name=$(basename "$sample_path" .fastq.gz)
      # adds every sample name to the array
      sample_names+=("$name")
      # adds every raw sample path to the analyse array
      to_analyse+=("$sample_path")
    done
    
    # sorts the array
    mapfile -t sample_names < <(printf '%s\n' "${sample_names[@]}" | sort -V)

    # counts the number of samples and echoes all samples
    num_samples=${#to_analyse[@]}
    echo "${sample_names[@]}"
  fi
  
  # echoes the number of samples
  echo " "
  echo "Number of samples: $num_samples"
  echo " "
}

run_fastqc(){
  # runs fastqc for all samples and saves the report in the directory '02_data_analysis/01_reports_fastqc'
  echo "Running fastQC"
  echo " "
  
  # creates the output directory
  mkdir -p "02_data_analysis/01_reports_fastqc/$cycle_num"

  if [[ "$seq_mode" == "PE" ]]; then
    # for every sample
    num_samples=${#to_analyse_R1[@]}
    for ((i=0; i<num_samples; i++)); do
      # runs fastqc for PE
      fastqc --outdir 02_data_analysis/01_reports_fastqc/$cycle_num ${to_analyse_R1[i]} ${to_analyse_R2[i]}
      echo " "
    done
    
  elif [[ "$seq_mode" == "SE" ]]; then
    # for every sample
    num_samples=${#to_analyse[@]}
    for ((i=0; i<num_samples; i++)); do 
      # runs fastqc for SE
      fastqc --outdir 02_data_analysis/01_reports_fastqc/$cycle_num ${to_analyse[i]}
      echo " "
    done
  fi
  
}

run_multiqc(){
  echo "Running multiQC"
  # runs in the subdirectory with all of the fastqc reports (the subdirectory of the current cycle)
  # all of the generated fastqc reports from the beggining will be used by multiqc
  # the multiqc report will be stored in the file of the current cycle
  mkdir -p "02_data_analysis/02_reports_multiqc/$cycle_num"
  multiqc 02_data_analysis/01_reports_fastqc/ -o 02_data_analysis/02_reports_multiqc/$cycle_num
}

prepare_trimmomatic(){
  # asks the user to specify the options and stores those options.
  
  sample_name=$1
  echo " "
  echo "Preparing to run Trimmomatic on $sample_name..."
  echo " "

  # shows the standard commands for PE or SE
  if [[ "$seq_mode" == "PE" ]]; then
    echo "Example of standard command:"
    echo "trimmomatic PE -threads 4 -phred33 sample_R1.fastq.gz sample_R2.fastq.gz sample_R1_trimP.fastq.gz sample_R1_trimU.fastq.gz sample_R2_trimP.fastq.gz sample_R2_trimU.fastq.gz"

  elif [[ "$seq_mode" == "SE" ]]; then
    echo "Example of standard command:"
    echo "trimmomatic SE -threads 4 -phred33 sample.fastq.gz sample_trimm.fastq.gz"
  fi

  echo " "
  echo "List of options: (more options are available, check Trimmomatic Manual)"  
  echo " "
  echo "ILLUMINACLIP:[fastaWithAdaptersEtc]:[seed mismatches]:[palindrome clip threshold]:[simple clip threshold] - cut adapter and other illumina-specific sequences from the read. Example: ILLUMINACLIP:$working_directory/miniconda3/envs/tools_qc/share/trimmomatic-0.41-0/adapters/TruSeq3-PE-2.fa:2:35:10"
  echo "LEADING:[int] - cut bases off the start of a read, if below a threshold quality."
  echo "TRAILING:[int] - cut bases off the end of a read, if below a threshold quality."
  echo "SLIDINGWINDOW:[int]:[int] - performs a sliding window trimming approach. It starts scanning at the 5' end and clips the read once the average quality within the window falls below a threshold."
  echo "MINLEN:[int] - drop the read if it is below a specified length."
  echo "MAXINFO:[targetLength]:[strictness] - an adaptive quality trimmer which balances read length and error rate to maximise the value of each read."
  echo "CROP:[length] - cut the read to a specified length by removing bases from the end."
  echo "HEADCROP:[length] - cut the specified number of bases from the start of the read."
  echo " "
  
  # asks the user for the desired options
  echo "Specify the options in a single line:"
  read options
  echo " "
}

run_trimmomatic(){
  # by default, this function always uses the raw files (not trimmed ones)

  # uses the argument of function prepare_trimmomatic as options for trimmomatic
  options=$1
    
  # creates the output directory
  mkdir -p "03_trimmed_data/01_trimmomatic/$cycle_num"

  if [[ "$seq_mode" == "PE" ]]; then
    
    # removes every elements from the arrays with the files to analyse
    to_analyse_R1=()
    to_analyse_R2=()
      
    # asks the user if it should trim all samples
    echo "Trim all samples? (YES or NO)"
    read all_samples
      
    # for every sample
    num_samples=${#sample_names_R1[@]}
    for ((i=0; i<num_samples; i++)); do
      
      # if the user does not want to trim all samples
      # asks if it should trim each specific sample
      if [[ "$all_samples" != "YES" ]]; then
        echo " "
        echo "Trim ${sample_names_R1[i]%%_R*}? (YES or NO)"
        read trim_sample
      else
        trim_sample="YES"
      fi
      
      # if the answer to the previous question is YES
      # (trim that specifi sample)
      if [[ "$trim_sample" != "NO" ]]; then 
      
        # it uses only the sample name
        prepare_trimmomatic ${sample_names_R1[i]%%_R*}
      
        echo "Running Trimmomatic on ${sample_names_R1[i]%%_R*}..."
        echo " "
        
        # do the name of output files
        # e.g. 03_trimmed_data/01_trimmomatic/1/MD13_R1_trimP_1.fastq.gz
        output_1_trimP="03_trimmed_data/01_trimmomatic/$cycle_num/${sample_names_R1[i]}_trimP_$cycle_num.fastq.gz"
        output_1_trimU="03_trimmed_data/01_trimmomatic/$cycle_num/${sample_names_R1[i]}_trimU_$cycle_num.fastq.gz"
        output_2_trimP="03_trimmed_data/01_trimmomatic/$cycle_num/${sample_names_R2[i]}_trimP_$cycle_num.fastq.gz"
        output_2_trimU="03_trimmed_data/01_trimmomatic/$cycle_num/${sample_names_R2[i]}_trimU_$cycle_num.fastq.gz"
  
        trimmomatic PE -threads 4 -phred33 01_raw_data/${sample_names_R1[i]}.fastq.gz 01_raw_data/${sample_names_R2[i]}.fastq.gz $output_1_trimP $output_1_trimU $output_2_trimP $output_2_trimU $options
          
        # adds the new R1 and R2 trimP file paths to the array
        to_analyse_R1+=("$output_1_trimP")
        to_analyse_R2+=("$output_2_trimP")
      fi
    done
  
  elif [[ "$seq_mode" == "SE" ]]; then
      
    # removes every elements from the arrays with the files to analyse
    to_analyse=()
      
    # asks the user if it should trim all samples
    echo "Trim all samples? (YES or NO)"
    read all_samples
    echo " "
        
    # for every sample
    num_samples=${#sample_names[@]}
    for ((i=0; i<num_samples; i++)); do
        
      # if the user does not want to trim all samples
      # asks if it should trim each specific sample
      if [[ "$all_samples" != "YES" ]]; then
        echo "Trim ${sample_names[i]}? (YES or NO)"
        read trim_sample
        echo " "
      else
        trim_sample="YES"
      fi
      
      # if the answer to the previous question is YES
      # (trim that specifi sample)
      if [[ "$trim_sample" != "NO" ]]; then 
      
        # it uses only the sample name
        prepare_trimmomatic ${sample_names[i]}
      
        echo "Running Trimmomatic on ${sample_names[i]}..."
        echo ""
    
        # do the name of output files
        output_trim="03_trimmed_data/01_trimmomatic/$cycle_num/${sample_names[i]}_trimm_$cycle_num.fastq.gz"
    
        trimmomatic SE -threads 4 -phred33 01_raw_data/${sample_names[i]}.fastq.gz $output_trim $options
        echo ""
          
        # adds the new trimP file path to the array
        to_analyse+=("$output_trim")
      fi
    done
    fi
    
      echo " "
      echo "The trimmed files are ready in folder '03_trimmed_data/01_trimmomatic/$cycle_num'."
      echo " "
}

prepare_fastp(){
  # asks if the user wants to specify any options and, if so, it stores the options.
  
  sample_name=$1
  
  echo "Preparing to run FastP on $sample_name..."
  echo " "

  # shows the standard commands for PE or SE
  if [[ "$seq_mode" == "PE" ]]; then
    echo "Example of standard command:"
    echo "fastp -i sample_R1.fastq.gz -I sample_R2.fastq.gz -o sample_R1.fastq.gz -O sample_R2.fastq.gz --html sample.html --failed_out sample.txt"

  elif [[ "$seq_mode" == "SE" ]]; then
    echo "Example of standard command:"
    echo "fastp -i sample_R1.fastq.gz -o sample_R1.fastq.gz --html sample.html --failed_out sample.txt"
  fi

  echo " "
  echo "List of options: (more options are available, check fastP Manual)"  
  echo " "
  echo "--detect_adapter_for_pe: enables the adapter auto-detection for PE data."
  echo "-D: enable deduplication to drop the duplicated reads/pairs."
  echo "--dup_calc_accuracy [int]: accuracy level to calculate duplication (1~6)."
  echo "-g: force polyG tail trimming."
  echo "-l [int]: reads shorter than length_required will be discarded."
  echo "-p: enable overrepresented sequence analysis. "
  echo " "
    
  # asks the user for the desired options
  echo "Specify the options in a single line:"
  read options
  echo " "
}

run_fastp(){
  # by default, this function always uses the raw files (not trimmed ones)
    
  # creates the output directory
  mkdir -p "03_trimmed_data/01_fastp/$cycle_num"

  if [[ "$seq_mode" == "PE" ]]; then
    
    # removes every elements from the arrays with the files to analyse
    to_analyse_R1=()
    to_analyse_R2=()
    
    # asks the user if it should trim all samples
    echo "Trim all samples? (YES or NO)"
    read all_samples
    echo " "
      
    # for every sample
    num_samples=${#sample_names_R1[@]}
    for ((i=0; i<num_samples; i++)); do
      
      # if the user does not want to trim all samples
      # asks if it should trim each specific sample
      if [[ "$all_samples" != "YES" ]]; then
        echo "Trim ${sample_names_R1[i]%%_R*}? (YES or NO)"
        read trim_sample
        echo " "
      else
        trim_sample="YES"
      fi
      
      # if the answer to the previous question is YES
      # (trim that specifi sample)
      if [[ "$trim_sample" != "NO" ]]; then      
      
        echo " "
        prepare_fastp ${sample_names_R1[i]%%_R*}
        
        echo "Running fastP on ${sample_names_R1[i]%%_R*}..."
        echo " "
        
        # do the name of output files
        # e.g. 03_trimmed_data/01_fastp/1/MD13_R1_fp_1.fastq.gz
        # e.g. 03_trimmed_data/01_fastp/1/MD13_R2_fp_1.fastq.gz
        output_1="03_trimmed_data/01_fastp/$cycle_num/${sample_names_R1[i]}_fp_$cycle_num.fastq.gz"
        output_2="03_trimmed_data/01_fastp/$cycle_num/${sample_names_R2[i]}_fp_$cycle_num.fastq.gz"
        
        # e.g 03_trimmed_data/01_fastp/1/MD13
        output_file="03_trimmed_data/01_fastp/$cycle_num/${sample_names_R1[i]%%_R*}"
        
        fastp -i 01_raw_data/${sample_names_R1[i]}.fastq.gz -I 01_raw_data/${sample_names_R2[i]}.fastq.gz -o $output_1 -O $output_2 $options --json $output_file.json --html $output_file.html --failed_out $output_file.txt
  
        # adds the new R1 and R2 trimP file paths to the array
        to_analyse_R1+=("$output_1")
        to_analyse_R2+=("$output_2")
      fi
    done
  
  elif [[ "$seq_mode" == "SE" ]]; then
      
    # removes every elements from the array with the files to analyse
    to_analyse=()
      
    # asks the user if it should trim all samples
    echo "Trim all samples? (YES or NO)"
    read all_samples
    echo " "
      
    # for every sample
    num_samples=${#sample_names[@]}
    for ((i=0; i<num_samples; i++)); do
      
      # if the user does not want to trim all samples
      # asks if it should trim each specific sample
      if [[ "$all_samples" != "YES" ]]; then
        echo "Trim ${sample_names[i]}? (YES or NO)"
        read trim_sample
        echo " "
      else
        trim_sample="YES"
      fi
      
      # if the answer to the previous question is YES
      # (trim that specifi sample)
      if [[ "$trim_sample" != "NO" ]]; then 
      
        echo " "
        prepare_fastp ${sample_names[i]}
      
        echo "Running fastP on ${sample_names[i]}..."
        echo " "
        
        # do the name of output file
        # e.g. 03_trimmed_data/01_fastp/1/MD13_fp_1.fastq.gz
        output="03_trimmed_data/01_fastp/$cycle_num/${sample_names[i]}_fp_$cycle_num.fastq.gz"
        
        # e.g 03_trimmed_data/01_fastp/1/MD13
        output_file="03_trimmed_data/01_fastp/$cycle_num/${sample_names[i]}"
        
        fastp -i 01_raw_data/${sample_names[i]}.fastq.gz -o $output $options --json $output_file.json --html $output_file.html --failed_out $output_file.txt
  
        # adds the new R1 and R2 trimP file paths to the array
        to_analyse+=("$output")
      fi
    done
  fi
    
  echo " "
  echo "The trimmed files are ready in folder '03_trimmed_data/01_fastp/$cycle_num'."
  echo " "
}

### Program

# sets the working directory
cd $working_directory/$project

# copies the raw data to the directory '01_raw_data'
rsync path_to_raw_data/*.fastq.gz Project_ibbc_Beatriz_Alves/01_raw_data/

# asks if the data is SE or PE 
echo "Is the data SE our PE?"
read seq_mode
echo " "

create_sample_arrays

# activates conda and the environment tools_qc
# tools_qc is the environment in which fastqc, multiqc, trimmomatic and fastp need to be installed
source ~/miniconda3/etc/profile.d/conda.sh
conda activate $environment

# the variable cycle_num is used to modify the update the name of the subdirectories 
# that will be created and the name of the files that will be generated for every 
# data_analysis-trimming cycle, to prevent files being overwritten
# we start at cicle 0 with the analysis of raw files

# e.g. samples in samples/ wilh have their reports in 
#      02_data_analysis/01_reports_fastqc/0/ and 02_data_analysis/02_reports_multiqc/0/

# e.g. samples in 03_trimmed_data/01_trimmomatic/3/ wilh have their reports in 
#      02_data_analysis/01_reports_fastqc/3/ and 02_data_analysis/02_reports_multiqc/3/

cycle_num=0

# runs fastqc
run_fastqc

# runs multiqc
run_multiqc 

echo " "
echo "The fastQC and multiQC reports are ready in folders '02_data_analysis/01_reports_fastqc/$cycle_num' and '02_data_analysis/02_reports_multiqc/$cycle_num'."
echo " "
echo "Proceed with the trimming? (YES or NO)"
read proceed
echo " "

# increments the variable, meaning the files created after this point will be 
# stored in different subdirectories, to prevent files being overwritten
((cycle_num += 1))

# asks the user to use trimmomatic or fastp
if [[ "$proceed" != "NO" ]]; then
  echo "Use Trimmomatic or FastP? (TRIM or FP)"
  read trim_or_fp
  echo " "
fi

# if the user wants to proceed with trimming
while [[ "$proceed" != "NO" ]]; do

  if [[ "$trim_or_fp" == "TRIM" ]]; then
    # running trimmomatic
    run_trimmomatic 
  
  elif [[ "$trim_or_fp" == "FP" ]]; then
    # running fastp
    run_fastp 
  fi
  
  # runs fastqc
  run_fastqc

  # runs multiqc
  run_multiqc 
  
  echo " "
  echo "The fastQC and multiQC reports are ready in folders '02_data_analysis/01_reports_fastqc/$cycle_num' and '02_data_analysis/02_reports_multiqc/$cycle_num'."
  
  # increments the variable
  ((cycle_num += 1))  
  
  echo " "
  echo "Proceed with the trimming? (YES or NO)"
  read proceed
  echo " "
  
done