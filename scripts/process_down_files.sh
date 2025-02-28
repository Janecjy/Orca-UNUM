# Arguments: $1 = directory name

RESULTS_DIR=$1

for resultfile in `find "$RESULTS_DIR/$dir" -type f -name 'down-*'`; do
    python3 process_down_files.py $resultfile

    # Replace down- with trimmed- in the resultfile name
    trimmedname=`echo $resultfile | sed 's/down-/trimmed-/'`
    sumname=`echo $resultfile | sed 's/down-/trimmedsum-/'`

    $HOME/ConstrainedOrca/rl-module/mm-thr 500 $trimmedname 1>tmp 2>$sumname
    rm tmp
done