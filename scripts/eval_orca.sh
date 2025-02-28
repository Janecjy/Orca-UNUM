# Arguments:
# $1: model_name
# $2: trace directory
# $3: results directory
# $4: start run
# $5: end run
# $6: constraints_id
# $7: bdp_multiplier

if [ "$#" -ne 7 ]; then
  echo "eval_orca.sh [ERROR] Only $# args found. Expected 7"
  echo "Usage: $0 <model_name> <trace_dir> <results_dir> <start_run> <end_run> <constraints_id>"
  exit 1
fi

model_name=$1
trace_dir=$2
results_dir=$3
start_run=$4
end_run=$5
constraints_id=$6
bdp_multiplier=$7

# deep buffer = 11
if [[ "$constraints_id" == 11 ]]; then
    if (( $(echo "$bdp_multiplier <= 2" | bc -l) )); then
        echo "[ERROR] why are you evaluating deep buffer model with such a small qsize?"
        exit 1
    fi
fi

# shallow buffer = 12
if [[ "$constraints_id" == 12 ]]; then
    if (( $(echo "$bdp_multiplier >= 2" | bc -l) )); then
        echo "[ERROR] why are you evaluating shallow buffer model with such a large qsize?"
        exit 1
    fi
fi

results_dir=$results_dir/BDP_$bdp_multiplier/constraints_id_$constraints_id/
echo "Will save results to $results_dir. Will create if not existing"
mkdir -p $results_dir

eval_k_steps=1
eval_k_symbolic_components=25
reward_mode="raw-sym"

# Running only for 1 epochs for quick evaluation, followed by 1500 epochs for symbolic reward calculation.
max_eval_actor_epochs=30

# Use seed 0 for eval.
seed=0

fixed_bw_traces=("wired6" "wired12" "wired24" "wired48" "wired96" "wired192")

# Construct the runs array.
runs=($(seq $start_run $end_run))

# Execute the experiments 5 times.
for run in ${runs[@]}
do
    # Iterate over all traces in the trace directory.
    for trace in $(ls $trace_dir)
    do
        # Check if the trace is a file.
        if [ -f $trace_dir/$trace ]
        then
            # If the trace is a fixed bandwidth trace, then run only if it is in the fixed_bw_traces list.
            # if [[ "$trace_dir" != *"sage_traces"* ]]; then
            #     if [[ $trace == *"wired"* ]]
            #     then
            #         if [[ ! " ${fixed_bw_traces[@]} " =~ " ${trace} " ]]
            #         then
            #             echo "Skipping $trace. Fixed bandwidth trace not in traces of concern."
            #             continue
            #         fi
            #     fi
            # fi
            
            echo "[INFO] Running evaluation for $trace."

            # Run evaluation.
            C3_TRACE_DIR=$trace_dir ./scripts/run_eval.sh \
                $model_name \
                $trace \
                $eval_k_steps \
                $eval_k_symbolic_components \
                $reward_mode \
                $max_eval_actor_epochs \
                $seed \
                $constraints_id \
                0.25 \
                15 \
                $bdp_multiplier

            echo "[INFO] Evaluation completed for $trace. Sleeping 5 seconds."
            sleep 5
        else
            echo "Skipping $trace. Not a file."
        fi
    done

    # Move the result files from /mydata/log to the results directory.
    mkdir -p ${results_dir}/run${run}
    mv /mydata/log/* ${results_dir}/run${run}/

    # Also move the rl-module/evaluation_log/seed0 directory to the results directory.
    mv ./rl-module/evaluation_log/seed0 ${results_dir}/run${run}/evaluation_log
done
