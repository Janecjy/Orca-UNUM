import os
import sys

# Check if a file path is provided as an argument
if len(sys.argv) < 2:
    print("Usage: python3 get_bandwidth.py <file_path>")
    sys.exit(1)

# Get the file path from the command line argument
file_path = sys.argv[1]

BYTES_PER_PKT = 1500.0
MILLISEC_IN_SEC = 1000.0
BITS_IN_BYTE = 8.0

def get_max_throughput(file_path):
    try:
        with open(file_path, 'r') as f:
            packet_times = [int(line.strip()) for line in f]
        
        interval = 1000  # ms
        max_time = max(packet_times) if packet_times else 0
        throughput_results = []

        for start_time in range(0, max_time + interval, interval):
            end_time = start_time + interval
            packets_in_interval = [pkt_time for pkt_time in packet_times if start_time <= pkt_time < end_time]
            throughput = len(packets_in_interval) * BYTES_PER_PKT * BITS_IN_BYTE / interval  # bps
            throughput_results.append(int(throughput))
        
        # Return the maximum throughput (or 0 if no data)
        return max(throughput_results)/1000.0 if throughput_results else 0
    
    except Exception as e:
        sys.stderr.write(f"Error processing file {file_path}: {str(e)}\n")
        return 0

if __name__ == '__main__':
    # Print the maximum throughput so it can be captured by $(command)
    max_throughput = get_max_throughput(file_path)
    print(max_throughput)