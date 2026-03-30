#!/bin/bash
#
if [ "0$1" = "0" ];then
   echo "usage $0 csvid"
   exit 1
fi
csv=/home/tecnico/snmpProject/csv/$1.csv
if [ ! -f $csv ];then
  echo "ERROR: $csv not found"
  exit 1
fi
outdir=/home/tecnico/snmpProject/out/$1
count=0
out=$outdir/preprocessed.$count.csv
if [ -d $outdir ];then
   if [ -f $out ];then
     count=`ls -l $outdir/preprocessed*.csv | wc -l`
     if [ $count -gt 0 ]; then
       out=$outdir/preprocessed.$count.csv 
     fi
   fi
else
  mkdir $outdir
fi
echo "DEBUG: count: $count"
sshExec=/home/tecnico/snmpProject/bin/sshexec
snmpGet=/home/tecnico/snmpProject/bin/getOnmsSnmpConfig.sh
cloginrc=/home/tecnico/.cloginrc
# function parse output
parseout () {
     pkgm=nopkgm
     isDnf=`grep /usr/bin/dnf $outdir/$1.$count.out | wc -l`
     if [ $isDnf -gt 0 ];then
       pkgm=/usr/bin/dnf 
     fi
     isYum=`grep /usr/bin/yum $outdir/$1.$count.out | wc -l`
     if [ $isDnf -eq 0 -a $isYum -gt 0 ];then
       pkgm=/usr/bin/yum
     fi
     isApt=`grep /usr/bin/apt $outdir/$1.$count.out | wc -l`
     if [ $isYum -eq 0 -a $isApt -gt 0 ];then
       pkgm=/usr/bin/apt 
     fi
     kernel=Kernel-Unknown
     kernelcount=`grep 'GNU/Linux' $outdir/$1.$count.out | wc -l`
     if [ $kernelcount -gt 0 ]; then
         kernel=`grep 'GNU/Linux' $outdir/$1.$count.out | sed 1q | sed -e "s/Welcome to //g" | sed -e "s/\r//g"| sed -e "s/ /:/g"`
     fi    
     issnmpd=SnmpdNotInstalled
     issnmpdyum=`grep net-snmp.x86_64 $outdir/$1.$count.out | grep -v grep | wc -l`
     issnmpdapt=`grep snmpd $outdir/$1.$count.out | grep installed | grep -v grep | wc -l`
     if [ $issnmpdyum -gt 0 -o $issnmpdapt -gt 0 ];then
        issnmpd=SnmpdInstalledNoSystemStart
        issnmpdcount=`grep 'Unit snmpd.service could not be found' $outdir/$1.$count.out | wc -l`
        if [ $issnmpdcount -eq 0 ];then
         issnmpd=`grep 'snmpd.service' $outdir/$1.$count.out | grep loaded |\
         awk -F ';' {'print "(snmpd.service:" $(NF-1),":",$NF'} | sed -e "s/ //g" | sed 1q | sed -e "s/\r//g"`
        fi
     fi
     isfirewall=firewall:no
     isfirewalldcount=`grep 'Unit firewalld.service could not be found ' $outdir/$1.$count.out | wc -l`
     if [ $isfirewalldcount -eq 0 ];then
         isfirewall=`grep 'firewalld.service' $outdir/$1.$count.out | grep loaded |\
         awk -F ';' {'print "(firewalld.service:" $(NF-1),":",$NF'} | sed -e "s/ //g" | sed 1q | sed -e "s/\r//g"`
     fi
     isufwcount=`grep 'Unit ufw.service could not be found ' $outdir/$1.$count.out | wc -l`
     if [ $isufwcount -eq 0 ];then
         isfirewall=`grep 'ufw.service' $outdir/$1.$count.out | grep loaded |\
         awk -F ';' {'print "(ufw.service:" $(NF-1),":",$NF'} | sed -e "s/ //g" | sed 1q | sed -e "s/\r//g"`
     fi
     issnmpdconf=SnmpNotConfigured
     issnmpdconfcount=`grep 'rocommunity comune 10.63.10.129' $outdir/$1.$count.out | wc -l`
     if [ $issnmpdconfcount -gt 0 ];then
        issnmpdconf=`grep 'rocommunity comune 10.63.10.129' $outdir/$1.$count.out| sed 1q |sed -e "s/ /:/g" |sed -e "s/\r//g"`
     fi
     echo "$2,$1,KO,$kernel;$issnmpd;$isfirewall;$issnmpdconf;$pkgm" >> $out
     echo "DEBUG: $0: $2,$1,KO,$kernel;$issnmpd;$isfirewall;$issnmpdconf;$pkgm"
}

# function to manage errors
managessherror () {
     timeout=`grep 'Connection timed out' $outdir/$1.$count.out | wc -l` 
     if [ $timeout -gt 0 ];then
       echo "$2,$1,KO,SSHTIMEOUT" >> $out
       echo "INFO: $0: $2,$1,KO,SSHTIMEOUT"
       return 1
     fi
     noroutetohost=`grep 'No route to host' $outdir/$1.$count.out | wc -l` 
     if [ $noroutetohost -gt 0 ];then
       echo "$2,$1,KO,NOROUTETOHOST" >> $out
       echo "INFO: $0: $2,$1,KO,NOROUTETOHOST"
       return 2
     fi
     permissiondenied=`grep 'Permission denied, please' $outdir/$1.$count.out | wc -l` 
     if [ $permissiondenied -gt 0 ];then
       echo "$2,$1,KO,PERMISSIONDENIED" >> $out
       echo "INFO: $0: $2,$1,KO,PERMISSIONDENIED"
       return 3
     fi
     permissiondenied=`grep 'Permission denied ' $outdir/$1.$count.out | grep publickey | wc -l` 
     if [ $permissiondenied -gt 0 ];then
       echo "$2,$1,KO,PERMISSIONDENIED" >> $out
       echo "INFO: $0: $2,$1,KO,PERMISSIONDENIED"
       return 4
     fi
     connectionrefused=`grep 'Connection refused' $outdir/$1.$count.out | wc -l` 
     if [ $connectionrefused -gt 0 ];then
       echo "$2,$1,KO,SSHCONNECTIONREFUSED" >> $out
       echo "INFO: $0: $2,$1,KO,SSHCONNECTIONREFUSED"
       return 5
     fi
     return 0
}
# command executed for pre check by sudo's user 
cmds="\
uname -ro,\
which apt,\
which yum,\
which dnf,\
sudo grep rocommunity /etc/snmp/snmpd.conf,\
sudo dnf list installed -y |grep net-snmp,\
sudo yum list installed -y |grep net-snmp,\
sudo apt list | grep installed |grep snmpd,\
sudo systemctl --no-pager status firewalld.service,\
sudo systemctl --no-pager status ufw.service,\
sudo systemctl --no-pager status snmpd\
"

# command executed for pre check by root user 
rootcmds="\
uname -ro,\
which apt,\
which yum,\
which dnf,\
grep rocommunity /etc/snmp/snmpd.conf,\
dnf list installed -y | grep net-snmp, \
yum list installed -y | grep net-snmp,\
apt list | grep installed | grep snmpd,\
systemctl --no-pager status firewalld.service,\
systemctl --no-pager status ufw.service,\
systemctl --no-pager status snmpd\
"
#
cat $csv | while read line
do ip=`echo $line | cut -d";" -f 2`    
   hn=`echo $line | cut -d";" -f 1`    
   #so=`echo $line | cut -d";" -f 3`    
   if [ "0$ip" = "0" ];then
        echo "$hn,,KO,NOVALIDIP" >> $out
        echo "INFO: $0: $hn,,KO,NOVALIDIP"
        continue
   fi
   $snmpGet $ip
   if [ $? -eq 0 ];then 
        echo "$hn,$ip,OK,SnmpActivated" >> $out
        echo "INFO: $0: $hn,$ip,OK,SnmpActivated"
        continue
  fi
  # username and password are found by sshexec
  commands=$cmds
  isuserroot=`grep $ip $cloginrc | grep username | grep root | sed 1q | wc -l`
  if [ $isuserroot -eq 1 ];then 
       commands=$rootcmds
  fi
  if [ ! -f $outdir/$ip.$count.out ]; then
     $sshExec -c "$commands" $ip | sed -e "s/\r//g" | sed -r "s/\x1B\[([0-9]{1,3}(;[0-9]{1,2};?)?)?[mGK]//g" | sed 's/[\x01-\x1F\x7F]//g'> $outdir/$ip.$count.out
  fi
  managessherror $ip $hn
  if [ $? -gt 0 ];then
     continue
  fi
  parseout $ip $hn
done
