#!/usr/bin/bash

# test variables
soplib_instances=("")
tsplib_instances=("")
binaries=("")
num_threads=32
repeat_count=3

# file variables
config=""
outfile=""
outfile_raw=""

# fill empty instances with all instances in folder
if [ ${#soplib_instances[@]} -eq 0 ]; then
    soplib_instances=($(ls soplib/*.sop | xargs -n 1 basename))
fi
if [ ${#tsplib_instances[@]} -eq 0 ]; then
    tsplib_instances=($(ls tsplib/*.sop | xargs -n 1 basename))
fi

# instance type loop
for instance_type in soplib tsplib; do
    # skip if no valid instances
    if [[ "$instance_type" == "soplib" && "${soplib_instances[0]}" == "" ]]; then
        echo "Skipping $instance_type: no valid instances to process."
        continue
    elif [[ "$instance_type" == "tsplib" && "${tsplib_instances[0]}" == "" ]]; then
        echo "Skipping $instance_type: no valid instances to process."
        continue
    fi

    # fill instances array
    if [[ "$instance_type" == "soplib" ]]; then
        instances=("${soplib_instances[@]}")
    else
        instances=("${tsplib_instances[@]}")
    fi
    
    # binary loop
    for binary in "${binaries[@]}"; do
        # set file names
        if [[ "$instance_type" == "soplib" ]]; then
            config="soplib_config_${binary}.txt"
            outfile="outfile_sop_${binary}.log"
            outfile_raw="outfile_sop_${binary}_raw.log"
        else
            config="tsplib_config_${binary}.txt"
            outfile="outfile_tsp_${binary}.log"
            outfile_raw="outfile_tsp_${binary}_raw.log"
        fi
        # clear files
        rm -f "$outfile"
        rm -f "$outfile_raw"
        # stdout info
        echo "$binary"

        # instance loop
        for instance in "${instances[@]}"; do
            # thread info to log
            echo "$num_threads" threads >> "$outfile"
            echo "$num_threads" threads >> "$outfile_raw"
            
            # repeat loop
            for index in $(seq 1 $repeat_count); do
                # stdout info
                echo "$instance" "$index"
                echo "$instance" "$index" >> "$outfile"
                echo "$instance" "$index" >> "$outfile_raw"
                
                # run binary
                output=$("./sop_solver_$binary" "$instance_type/$instance" "$num_threads" "$config")
                #output=$(echo "./sop_solver_$binary" "$instance_type/$instance" "$num_threads" "$config")
                
                # output to log files
                echo "$output" >> "$outfile_raw"
                # output summary
                if [[ $( echo "$output" | grep -E -o "[[:digit:]]+,[[:digit:]]+(.[[:digit:]]+)?" ) == "" ]]; then
                    echo NO TIMING DATA >> "$outfile"
                elif [[ $( echo "$output" | grep -E -o "instance timed out" ) != "" ]]; then
                    echo TIMED OUT >> "$outfile"
                else
                    echo "$output" | grep -E -o "[[:digit:]]+,[[:digit:]]+(.[[:digit:]]+)?" >> "$outfile" # add " | cut -d, -f2" to find only the time
                fi
                # new line separation
                echo >> "$outfile"
                echo >> "$outfile_raw"
            done
        done
    done
done
