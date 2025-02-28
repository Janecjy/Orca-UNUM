# Arguments:
# $1: trace directory
# $2: results directory
trace_dir=$1
results_dir=$2

del=10 
ul=192
uplink="wired$ul"

# Code to evaluate over *all* downlink traces. Changed to evaluation over a few.
# dl_array=`ls -p /proj/VerifiedMLSys/ConstrainedOrca/traces | grep -v  "/" | grep -v "-" | xargs`

# real_world_links=`ls /proj/VerifiedMLSys/ConstrainedOrca/traces/variable-links/`
# real_world_links_processed=""

# for item in $real_world_links; do
#   real_world_links_processed="$real_world_links_processed variable-links/$item"
# done

# dl_array="$dl_array $real_world_links_processed"

fixed_bw_traces=("wired6" "wired12" "wired24" "wired48" "wired96" "wired192")

# Constants used by tcp_eval.
port_base=44444

pushd ~/ConstrainedOrca
for tcp_algo_kernel in cubic vegas bbr reno; do
    sudo sysctl -w net.ipv4.tcp_congestion_control=$tcp_algo_kernel

    for run in 1 2; do
        echo "Run $run"

        # Duplicate code from eval_orca.sh to find the traces of interest.
        for downlink in $(ls $trace_dir)
        do
            tcp_algo=`sysctl net.ipv4.tcp_congestion_control | cut -d '=' -f2 | tr -d ' '`
            
            # Check if the trace is a file.
            if [ -f $trace_dir/$downlink ]
            then
                # If the trace is a fixed bandwidth trace, then run only if it is in the fixed_bw_traces list.
                
                # Use a default of 30Mbps for dl. Most time steps are less than 30Mbps in the variable link traces. For other traces, extract from the name.
                dl=30
                if [[ $downlink == *"wired"* ]]
                then
                    if [[ ! " ${fixed_bw_traces[@]} " =~ " ${downlink} " ]]
                    then
                        echo "Skipping $downlink. Fixed bandwidth trace not in traces of concern."
                        continue
                    fi

                    dl=`echo $downlink | grep -oP '\d+'`
                elif [[ $downlink == *"bump"* ]] || [[ $downlink == *"sawtooth"* ]] || [[ $downlink == *"mountain"* ]]
                then
                    dl=`echo $downlink | grep -oP '\d+$'`
                fi

                echo -e "Starting run with trace=${downlink//\//_}, dl=${dl}, ul=$ul with algo $tcp_algo"

                # Use qsize either 2*BDP or 10*BDP.
                bdp=$((2*dl*del/12))
                qsize=$((bdp*2))

                log_file="tcp_${tcp_algo}-${downlink//\//_}-${ul}-${del}-${qsize}"
                
                if [ -f "/mydata/log/down-$log_file" ]; then
                    echo -e "    Skipping. File already exists."
                    continue
                fi

                # Run the TCP evaluation binary.
                cur_dir=`pwd -P`
                path="${cur_dir}/rl-module"

                # Runs for 150 seconds and then stops.
                ${path}/tcp_eval ${port_base} ${path} ${tcp_algo} ${downlink} ${uplink} ${del} ${log_file} 150 ${qsize}

                # MAHIMAHI_BASE=10.64.0.1 sudo -u `whoami` mm-delay $del mm-link "/proj/VerifiedMLSys/ConstrainedOrca/traces/$uplink" "/proj/VerifiedMLSys/ConstrainedOrca/traces/${downlink}" --downlink-log=/mydata/log/down-$log_file --uplink-queue=droptail --uplink-queue-args="packets=$qsize" --downlink-queue=droptail --downlink-queue-args="packets=$qsize" -- sh -c 'sudo -u `whoami` ./src/client $MAHIMAHI_BASE 1 44444' &

                echo "[INFO] Evaluation completed for $downlink. Doing some analysis."
                out="sum-${log_file}.tr"
                echo ${log_file} >> /mydata/log/$out
                $path/mm-thr 500 /mydata/log/down-${log_file} 1>tmp_figure 2>res
                cat res >>/mydata/log/$out
                rm res tmp_figure

                sleep 5
            else
                echo "Skipping $downlink. Not a file."
            fi
        done

        # Move the result files from /mydata/log to the results directory.
        mkdir -p ${results_dir}/tcp_${tcp_algo_kernel}/run${run}
        mv /mydata/log/* ${results_dir}/tcp_${tcp_algo_kernel}/run${run}/
    done
done

popd