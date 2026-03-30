#!/bin/bash

in=$1
outdir=$2
expInstDnf=/home/tecnico/snmpProject/bin/sshsiadinstalldnf

grep ",SnmpdNotInstalled," $in | grep /usr/bin/dnf| awk -F',' {'print $1'} | while read ip
do  echo "DEBUG: $0: executing: $expInstDnf $ip >> $outdir/$ip.out"
   $expInstDnf $ip >> $outdir/$ip.out
done
