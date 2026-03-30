#!/bin/bash
sshExec=/home/tecnico/snmpProject/bin/sshexec
if [ "0$1" = "0" ];then
   echo "usage $0 csvid cmds"
   exit 1
fi
if [ "0$2" = "0" ];then
   echo "usage $0 csvid cmds"
   exit 1
fi
outdir=/home/tecnico/snmpProject/out/$1.logdir
csv=/home/tecnico/snmpProject/csv/$1.csv
cmds="$2"
if ! [[ -d $outdir ]];then
  mkdir $outdir
fi
if [ -f $csv ];then
  cat $csv | while read line
  do ip=`echo $line | cut -d";" -f 7`    
     hn=`echo $line | cut -d";" -f 6`    
     if [ "0$ip" = "0" ];then
        echo "$hn,NOVALIDIP" >> $outdir/$hn.log
        continue
     fi
     echo "DEBUG: parsing $ip,$hn"
     username="siad"
     password="\$\$Siad.ced%%"
     isroot=`echo $line | cut -d";" -f 1 | grep -i "no" | wc -l`    
     if [ $isroot -eq 1 ];then
        username=`echo $line | cut -d";" -f 4`    
        password=`echo $line | cut -d";" -f 5`    
        if [ "0$password" = "0" ];then
            echo "DEBUG: $ip blanck password try siad"
            username="siad"
            password="\$\$Siad.ced%%"
        fi
     fi
#
     $sshExec -u "$username" -p "$password" -c "$cmds" $ip >>$outdir/$ip.log
  done
fi
