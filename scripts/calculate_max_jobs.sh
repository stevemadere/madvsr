#!/bin/bash

# Calculate appropriate MAX_JOBS based on CPU cores and available memory
# Usage: export MAX_JOBS=$(./scripts/calculate_max_jobs.sh)

# 1. Get number of CPU cores allocated by Docker
CPU_QUOTA=$(cat /sys/fs/cgroup/cpu/cpu.cfs_quota_us)
CPU_PERIOD=$(cat /sys/fs/cgroup/cpu/cpu.cfs_period_us)

if [ "$CPU_QUOTA" -gt 0 ]; then
    CPU_CORES=$(( (CPU_QUOTA + CPU_PERIOD - 1) / CPU_PERIOD ))
else
    CPU_CORES=$(nproc)
fi

# 2. Get available memory in GB (rounding down)
# grep MemAvailable /proc/meminfo gives kB. Divide by 1024*1024 to get GB.
MEM_KB=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
MEM_GB=$((MEM_KB / 1024 / 1024))

# 3. Define memory required per job (in GB). 
# Heavy C++ compilations (like mmcv/pytorch extensions) can easily use 2-4GB per core.
# We'll be conservative and say 4GB per job to avoid OOM.
MEM_PER_JOB=4

# 4. Calculate max jobs based on memory
JOBS_BY_MEM=$((MEM_GB / MEM_PER_JOB))

# 5. MAX_JOBS is the minimum of CPU_CORES and JOBS_BY_MEM
# However, ensure at least 1 job.
if [ "$JOBS_BY_MEM" -lt 1 ]; then
    JOBS_BY_MEM=1
fi

if [ "$CPU_CORES" -lt "$JOBS_BY_MEM" ]; then
    MAX_JOBS="$CPU_CORES"
else
    MAX_JOBS="$JOBS_BY_MEM"
fi

echo "$MAX_JOBS"
