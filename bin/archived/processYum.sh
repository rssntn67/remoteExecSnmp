#!/bin/bash

in=$1
outdir=$2
expInstYum=/home/tecnico/snmpProject/bin/sshsiadinstallyum

grep ",SnmpdNotInstalled," $in | grep /usr/bin/yum| awk -F',' {'print $1'} | while read ip
do echo "DEBUG: executing: $expInstYum $ip >> $outdir/$ip.out"
   $expInstYum $ip >> $outdir/$ip.out
done
