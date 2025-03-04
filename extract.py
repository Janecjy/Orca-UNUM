import os
import re
import glob
import pandas as pd
import argparse
from tabulate import tabulate

def parse_sum_files(directory='.'):
    """
    Parse all files starting with 'sum*' in the given directory and extract
    numerical content related to capacity, throughput, delay, and utilization.
    
    Args:
        directory (str): Directory path where the files are located
        
    Returns:
        pandas.DataFrame: DataFrame containing parsed information
    """
    # Find all files matching the pattern
    sum_files = glob.glob(os.path.join(directory, "sum*"))
    
    if not sum_files:
        print(f"No files matching 'sum*' found in directory: {directory}")
        return pd.DataFrame()
    
    # Prepare data structure to hold the parsed information
    data = []
    
    # Define regex patterns to extract information
    filename_pattern = r"orca-cubic-wired(\d+)-wired(\d+)-(\d+)-(\d+)-(\d+)-learner(\d+)-v(\d+).*"
    capacity_pattern = r"Average capacity: ([\d.]+) Mbits/s"
    throughput_pattern = r"Average throughput: ([\d.]+) Mbits/s \(([\d.]+)% utilization\)"
    delay_95_pattern = r"95th percentile per-packet queueing delay: ([\d.]+) ms"
    delay_avg_pattern = r"Average per packet delay: ([\d.]+) ms"
    
    # Loop through all matching files
    for file_path in sum_files:
        file_name = os.path.basename(file_path)
        
        try:
            # Extract information from filename
            filename_match = re.search(filename_pattern, file_name)
            
            # Read file content
            with open(file_path, 'r') as f:
                content = f.read()
            
            # Extract metrics using regex
            capacity_match = re.search(capacity_pattern, content)
            throughput_match = re.search(throughput_pattern, content)
            delay_95_match = re.search(delay_95_pattern, content)
            delay_avg_match = re.search(delay_avg_pattern, content)
            
            # Prepare data dictionary for this file
            file_data = {
                    'file_name': file_name[:40]
            }
            
            # Add filename parameters if match found
            if filename_match:
                file_data.update({
                    'wired1': int(filename_match.group(1)),
                    'wired2': int(filename_match.group(2)),
                    'param1': int(filename_match.group(3)),
                    'param2': int(filename_match.group(4)),
                    'param3': int(filename_match.group(5)),
                    'learner': int(filename_match.group(6)),
                    'version': int(filename_match.group(7))
                })
            
            # Add metrics if matches found
            if capacity_match:
                file_data['capacity_mbps'] = float(capacity_match.group(1))
            
            if throughput_match:
                file_data['throughput_mbps'] = float(throughput_match.group(1))
                file_data['utilization_pct'] = float(throughput_match.group(2))
            
            if delay_95_match:
                file_data['delay_95th_ms'] = float(delay_95_match.group(1))
                
            if delay_avg_match:
                file_data['delay_avg_ms'] = float(delay_avg_match.group(1))
                
            # Add the parsed data to our list
            data.append(file_data)
            
        except Exception as e:
            print(f"Error processing file {file_path}: {e}")
    
    # Create DataFrame from parsed data
    df = pd.DataFrame(data)
    
    return df

def main():
    # Set up command line argument parsing
    parser = argparse.ArgumentParser(description='Parse sum files for network metrics.')
    parser.add_argument('directory', type=str, nargs='?', default='.',
                        help='Directory containing sum* files (default: current directory)')
    args = parser.parse_args()
    
    # Parse the files
    print(f"Parsing files from directory: {args.directory}")
    df = parse_sum_files(args.directory)
    
    if df.empty:
        return
    
    # Display the results
    print(f"\nParsed {len(df)} files successfully.\n")
    
    # Display key metrics for each file
    display_columns = [
        'file_name', 'capacity_mbps', 'throughput_mbps', 
        'utilization_pct', 'delay_95th_ms', 'delay_avg_ms'
    ]
    
    # Filter columns that actually exist in the dataframe
    display_columns = [col for col in display_columns if col in df.columns]
    
    # Display the data in a nice table format
    print(tabulate(df[display_columns], headers='keys', tablefmt='simple', floatfmt='.2f'))
    
    # Calculate and display summary statistics
    #print("\nSummary Statistics:")
    #stats_df = pd.DataFrame()
    
    #numeric_columns = [
    #    'capacity_mbps', 'throughput_mbps', 
    #    'utilization_pct', 'delay_95th_ms', 'delay_avg_ms'
    #]
    
    # Filter columns that actually exist in the dataframe
    #numeric_columns = [col for col in numeric_columns if col in df.columns]
    
    # Calculate statistics for each numeric column
    #for col in numeric_columns:
    #    stats_df[col] = [
    #        df[col].mean(),
    #        df[col].min(),
    #        df[col].max(),
    #        df[col].median(),
    #        df[col].std()
    #    ]
    
    #stats_df.index = ['Mean', 'Min', 'Max', 'Median', 'Std Dev']
    #print(tabulate(stats_df, headers='keys', tablefmt='grid', floatfmt='.2f'))

if __name__ == "__main__":
    main()

