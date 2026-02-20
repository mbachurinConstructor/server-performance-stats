#!/bin/bash 

cpu_info=$(top -l 1 | grep "CPU usage" | awk '{print 100-$7}')

# total memory in bytes 
total_mem=$(sysctl -n hw.memsize)

# page size 
page_size=$(vm_stat | grep "page size" | awk '{print $8}' | sed 's/\.//')

# free pages 
free_pages=$(vm_stat | grep "Pages free" | awk '{print $3}' | sed 's/\.//')

# calculate free memory
free_memory=$(echo "$free_pages * $page_size" | bc)

# calculate percentage
free_percent=$(echo "scale=2; 100 * $free_memory / $total_mem" | bc)

# inactive pages 
inactive_pages=$(vm_stat | grep "Pages inactive" | awk '{print $3}' | sed 's/\.//')

# total inactive memory 
inactive_mem=$(echo "$inactive_pages * $page_size" | bc)

# total available memory 
total_available_mem=$(echo "$inactive_mem + $free_memory" | bc)
avail_percent=$(echo "scale=2; 100 * $total_available_mem/$total_mem"|bc)

# values in GB 
total_gb=$(echo "scale=2; $total_mem/1073741824" | bc)
free_gb=$(echo "scale=2; $free_memory/1073741824" | bc)
available_gb=$(echo "scale=2; $total_available_mem/1073741824" | bc)


disk_line=$(df / | tail -1)

total_blocks=$(echo $disk_line | awk '{print $2}')
used_blocks=$(echo $disk_line | awk '{print $3}')
avail_blocks=$(echo $disk_line | awk '{print $4}')
capacity=$(echo $disk_line | awk '{print $5}' | sed 's/%//')

total_gb=$(echo "scale=2; $total_blocks * 512 / 1073741824" | bc)
used_gb=$(echo "scale=2; $used_blocks  * 512 / 1073741824" | bc)
avail_gb=$(echo "scale=2; $avail_blocks  * 512 / 1073741824" | bc)


echo "Total CPU Usage:                      $cpu_info %"

echo

echo "Total Memory:                         $total_gb GB"
echo "Free memory:                          $free_gb GB"
echo "Available memory:                     $available_gb GB"
echo "Percentage of free mem:               $free_percent %"
echo "Percentage of available mem:          $avail_percent %"

echo

echo "Total Disk Space:                     $total_gb GB"
echo "Used Disk:                            $used_gb GB"
echo "Available Disk:                       $avail_gb GB"

echo 

ps -arcwwxo "command %cpu" | head -6

echo 

ps -arcwwxo "command %mem" | head -6