#!/bin/bash
#install and activate snmpd
sshExec=/home/tecnico/snmpProject/bin/sshexec
snmpGet=/home/tecnico/snmpProject/bin/getOnmsSnmpConfig.sh
cloginrc=/home/tecnico/.cloginrc
#
commands="\
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
chkconfig snmpd on,\
sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
/etc/init.d/snmpd stop,\
/etc/init.d/snmpd start\
"
in=/home/tecnico/snmpProject/out/$1/preprocessed.0.csv
out=/home/tecnico/snmpProject/out/$1/processed.0.csv
outdir=/home/tecnico/snmpProject/out/$1
#
#
grep ',KO,' $in | grep yum| while read line
do hn=`echo $line | cut -d"," -f 1`
   ip=`echo $line | cut -d"," -f 2`
   cause=`echo $line | cut -d"," -f 4`
   echo "DEBUG: ---------------------------------------------"
   echo "DEBUG: $ip"
   echo "DEBUG: $cause"
     
   $sshExec -c "$commands" $ip >> $outdir/$ip.out
done
# update opennms the configuration
grep ',KO,' $in | grep yum | while read line
do hn=`echo $line | cut -d"," -f 1`
   ip=`echo $line | cut -d"," -f 2`
   curl -s -u admin:"COdiMI2019!" -X PUT -H "Content-Type: application/xml" -H "Accept: application/xml" -d "<snmp-info><community>comune</community><port>161</port><retries>1</retries><timeout>3000</timeout><version>v2c</version></snmp-info>" http://10.63.10.129:8980/opennms/rest/snmpConfig/$ip
   echo "DEBUG: executing: snmpwalk -c comune -v2c $ip .1.3.6.1.2.1.25.1.1"
   snmpwalk -c comune -v2c $ip .1.3.6.1.2.1.25.1.1
   if [ $? -eq 1 ];then
      echo "$hn,$ip,KO" >> $out
      echo "DEBUG: $hn,$ip,KO"
   else
      echo "$hn,$ip,OK" >> $out
      echo "DEBUG: $hn,$ip,OK"
   fi
done
