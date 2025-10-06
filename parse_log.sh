#!/usr/bin/bash
# usage: bash parse_log.sh > results.csv

# log variables
instance_type=("sop" "tsp")
binaries=("")

# output CSV header
echo "type,binary,instance,instance_size,precedance_density,final_cost,final_time,enumerated_nodes,thread_stop_requested,thread_stop_check,thread_stopped_successfully,total_blocked_attempts,total_blocked_time,total_work_stolen,steal_misses,active_time,gp_const,gp_remaining,total_work_done_in_threads,total_work_remaining_in_threads,total_global_work_done,percentage_of_work_done"

# parse logs
for type in "${instance_type[@]}"; do
    for binary in "${binaries[@]}"; do
        # set log file
        file="outfile_${type}_${binary}_raw.log"
        # skip if missing
        [ -e "$file" ] || continue
        
        # awk extract
        awk -v type="$type" -v binary="$binary" '
        # initialize variables
        BEGIN {
            instance = "";
            final_cost = "";
            final_time = "";
            precedance_density = "";
            instance_size = "";
            enumerated_nodes = "";
            stop_req = "";
            stop_check = "";
            stop_succ = "";
            blocked_attempts = "";
            blocked_time = "";
            work_stolen = "";
            steal_misses = "";
            active_time = "";
            gp_const = "";
            gp_remaining = "";
            work_done_threads = "";
            work_remaining_threads = "";
            global_work_done = "";
            work_done_percent = "";
        }

        # start of new instance
        /^Input file is/ {
            # output previous instance
            if (instance != "") {
                print type "," binary "," instance "," instance_size "," precedance_density "," final_cost "," final_time "," enumerated_nodes "," stop_req "," stop_check "," stop_succ "," blocked_attempts "," blocked_time "," work_stolen "," steal_misses "," active_time "," gp_const "," gp_remaining "," work_done_threads "," work_remaining_threads "," global_work_done "," work_done_percent ;
            }
            # get new instance name
            n = split($0, arr, "/");
            instance = arr[n];
            # reset variables
            instance_size = "";
            precedance_density = "";
            final_cost = "";
            final_time = "";
            enumerated_nodes = "";
            stop_req = "";
            stop_check = "";
            stop_succ = "";
            blocked_attempts = "";
            blocked_time = "";
            work_stolen = "";
            steal_misses = "";
            active_time = "";
            gp_const = "";
            gp_remaining = "";
            work_done_threads = "";
            work_remaining_threads = "";
            global_work_done = "";
            work_done_percent = "";
        }
        
        /^Instance size is/ { instance_size = $4; }

        /^Precedance Density =/ { precedance_density = $4; }

        /best_cost:/ {
            split($2, arr, ",");
            final_cost = arr[1];
            final_time = arr[2];
        }

        /^Total enumerated nodes:/ { enumerated_nodes = $4; }
        
        /^thread stop requested:/ { stop_req = $4; }
        
        /^thread stop check:/ { stop_check = $4; }
        
        /^thread stopped successfully:/ { stop_succ = $4; }
        
        /^Total blocked attempts:/ { blocked_attempts = $4; }

        /^Total blocked time:/ { blocked_time = $4; }

        /^total work stolen:/ { work_stolen = $4; }
        
        /^steal misses:/ { steal_misses = $3; }
        
        /^active time:/ { active_time = $3; }
        
        /^gp const:/ { gp_const = $3; }
        
        /^gp remaining:/ { gp_remaining = $3; }
        
        /^Total Work done in threads:/ { work_done_threads = $6; }
        
        /^Total Work remaining in threads:/ { work_remaining_threads = $6; }
        
        /^Total global work done:/ { global_work_done = $5; }
        
        /^Percentage of work done:/ { work_done_percent = $5; }
        
        # output last instance
        END {
            if (instance != "") {
                print type "," binary "," instance "," instance_size "," precedance_density "," final_cost "," final_time "," enumerated_nodes "," stop_req "," stop_check "," stop_succ "," blocked_attempts "," blocked_time "," work_stolen "," steal_misses "," active_time "," gp_const "," gp_remaining "," work_done_threads "," work_remaining_threads "," global_work_done "," work_done_percent ;
            }
        }
        ' "$file"
    done
done
