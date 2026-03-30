#!/bin/bash

in=$1
outdir=$2
expInstApt=/home/tecnico/snmpProject/bin/sshsiadinstallapt

grep ",SnmpdNotInstalled," $in | grep /usr/bin/apt| awk -F',' {'print $1'} | while read ip
do echo "DEBUG: $0: executing $expInstApt $ip >> $outdir/$ip.out"
   $expInstApt $ip >> $outdir/$ip.out
done
