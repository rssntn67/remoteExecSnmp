#!/bin/bash

in=$1
outdir=$2
processed=$outdir/processed.csv

grep ",KO," $in | grep /usr/bin/apt | grep ',snmpd' | awk -F',' {'print $1'} | while read ip
do grep "$ip,SnmpNotActivated" $processed 
   if [ $? -eq 0 ];then
     echo "DEBUG: $0: executing $expFixSnmpd $ip >> $outdir/$ip.out"
     $expFixSnmpd $ip >> $outdir/$ip.out
   fi
done
