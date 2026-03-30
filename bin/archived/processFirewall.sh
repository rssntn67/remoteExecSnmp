#!/bin/bash

in=$1
outdir=$2
expFire=/home/tecnico/snmpProject/bin/sshsiadfirewall
grep ",KO," $in | grep /usr/bin/yum |grep 'snmpd.service:loaded' |  awk -F',' {'print $1'} | while read ip
do echo "DEBUG: $0: executing $expFire $ip  >> $outdir/$ip.out"
   $expFire $ip  >> $outdir/$ip.out
done
