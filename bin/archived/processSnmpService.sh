#!/bin/bash

in=$1
outdir=$2
expFixSnmpd=/home/tecnico/snmpProject/bin/sshsiadfixsnmpconf

grep ",KO," $in | grep ',snmpd.service' | awk -F',' {'print $1'} | while read ip
do echo "DEBUG: $0: executing $expFixSnmpd $ip >> $outdir/$ip.out"
   $expFixSnmpd $ip >> $outdir/$ip.out
done
