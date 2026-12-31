#!/usr/bin/env bash
# CPU (% of one core), Intel GPU time and PSS of a process over N seconds. Usage: measure.sh PID N
p=$1; n=$2
gpu() { cat /proc/$p/fdinfo/* 2>/dev/null | awk '/drm-client-id/{id=$2} /drm-engine-render/{g[id]=$2} END{for(i in g)s+=g[i]; print s+0}'; }
cpu() { awk '{print $14+$15}' /proc/$p/stat; }
c1=$(cpu); g1=$(gpu); sleep "$n"; c2=$(cpu); g2=$(gpu)
awk -v c=$((c2-c1)) -v g=$((g2-g1)) -v n="$n" -v h="$(getconf CLK_TCK)" -v m="$(awk '/^Pss:/{print $2}' /proc/$p/smaps_rollup)" 'BEGIN{printf "cpu=%.1f%% gpu=%.1f%% pss=%.0fMB\n",100*c/h/n,g/1e7/n,m/1024}'
