#!/bin/bash
#install and activate snmpd
sshExec=/home/tecnico/snmpProject/bin/sshexec
snmpGet=/home/tecnico/snmpProject/bin/getOnmsSnmpConfig.sh
cloginrc=/home/tecnico/.cloginrc
#
restart="sudo systemctl restart snmpd"
rootrestart="systemctl restart snmpd"
start="sudo systemctl start snmpd"
rootstart="systemctl start snmpd"
#
installapt="\
sudo apt-get -o acquire::http::proxy=http://cdmproxy.comune.milano.it:8080 update,\
sudo sh -c 'apt-get -o acquire::http::proxy=http://cdmproxy.comune.milano.it:8080 install -y snmpd'\
"
#
rootinstallapt="\
sudo apt-get -o acquire::http::proxy=http://cdmproxy.comune.milano.it:8080 update,\
sudo sh -c 'apt-get -o acquire::http::proxy=http://cdmproxy.comune.milano.it:8080 install -y snmpd'\
"
#
snmpdapt="\
sudo cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
sudo sh -c 'echo agentAddress udp:161 > /etc/snmp/snmpd.conf',\
sudo sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sudo sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf',\
sudo ufw allow 161/udp
"
#
rootsnmpdapt="\
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
sh -c 'echo agentAddress udp:161 > /etc/snmp/snmpd.conf',\
sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf',\
ufw allow 161/udp
"
#
fixstart="sudo sh -c '. /etc/default/snmpd;/usr/sbin/snmpd \$SNMPDOPTS'"
rootfixstart="sh -c '. /etc/default/snmpd;/usr/sbin/snmpd \$SNMPDOPTS'"
#
#
installdnf="sudo dnf --disablerepo=pgdg* --disablerepo=cassandra install net-snmp net-snmp-utils -y"
rootinstalldnf="dnf --disablerepo=pgdg* --disablerepo=cassandra install net-snmp net-snmp-utils -y"
snmpddnf="\
sudo cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
sudo sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sudo sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf'\
"
#
rootsnmpddnf="\
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf'\
"
#
installyum="\
sudo cp /etc/yum.repos.d/CentOS-Base.repo .,\
sudo sh -c 'sed -e "s/mirrorlist/#mirrorlist/g" CentOS-Base.repo |\ 
 sed -e "s/#baseurl/baseurl/g" |\
 sed -e "s/mirror.centos.org/vault.centos.org/g" >/etc/yum.repos.d/CentOS-Base.repo',\
sudo yum\
 --disablerepo=epel*\
 --disablerepo=anaconda*\
 --disablerepo=zabbix*\
 --disablerepo=extr*\
 --disablerepo=pg*\
 --disablerepo=mysql*\
 --disablerepo=gf*\
 install net-snmp net-snmp-utils -y,\
sudo cp CentOS-Base.repo /etc/yum.repos.d/CentOS-Base.repo\
"
#
snmpdyum="\
sudo cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
sudo firewall-cmd --zone=public --add-port=161/tcp --permanent,\
sudo firewall-cmd --zone=public --add-port=161/udp --permanent,\
sudo firewall-cmd --reload,\
sudo sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sudo sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf'\
"
#
rootsnmpdyum="\
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bck,\
firewall-cmd --zone=public --add-port=161/tcp --permanent,\
firewall-cmd --zone=public --add-port=161/udp --permanent,\
firewall-cmd --reload,\
sh -c 'echo rocommunity comune 10.63.10.129>>/etc/snmp/snmpd.conf',\
sh -c 'echo rocommunity comune 127.0.0.1 >> /etc/snmp/snmpd.conf'\
"
#
rootinstallyum="\
cp /etc/yum.repos.d/CentOS-Base.repo .,\
sh -c 'sed -e "s/mirrorlist/#mirrorlist/g" CentOS-Base.repo |\ 
 sed -e "s/#baseurl/baseurl/g" |\
 sed -e "s/mirror.centos.org/vault.centos.org/g" >/etc/yum.repos.d/CentOS-Base.repo',\
yum --disablerepo=epel* \
--disablerepo=anaconda* \
--disablerepo=zabbix* \
--disablerepo=extr* \
--disablerepo=pg* \
--disablerepo=mysql* \
--disablerepo=gf* \
install net-snmp net-snmp-utils -y,\
cp CentOS-Base.repo /etc/yum.repos.d/CentOS-Base.repo\
"
# main logic
outdir=/home/tecnico/snmpProject/out/$1
if [ ! -d $outdir ];then
   echo "ERROR: outdir $outdir does not exists: exiting"
   exit 1
fi
# set the preprocess file to parse
in=$outdir/preprocessed.0.csv
if [ ! -f $in ];then
   echo "ERROR: in $in does not exists: exiting"
   exit 1
fi
in=`ls $outdir/preprocessed*.csv | sort -u | tail -1`
# set the output
count=`echo $in | awk -F'.' {'print $(NF-1)'}`
out=$outdir/processed.$count.csv
echo "DEBUG: $0: count: $count"
echo "DEBUG: $0: outdir: $outdir"
echo "DEBUG: $0: in: $in"
echo "DEBUG: $0: out: $out"
grep ',KO,' $in |  grep -v 'Red Hat Enterprise Linux Server'| grep -v NOVALIDIP | grep -v SSHERROR | grep -v SSHTIMEOUT | grep -v NOROUTETOHOST |grep -v PERMISSIONDENIED | grep -v SSHCONNECTIONREFUSED | while read line
do hn=`echo $line | cut -d"," -f 1`
   ip=`echo $line | cut -d"," -f 2`
   cause=`echo $line | cut -d"," -f 4`
   echo "DEBUG: ---------------------------------------------"
   echo "DEBUG: $ip"
   echo "DEBUG: $cause"
   isNotSnmpInstalled=`echo $cause | grep ';SnmpdNotInstalled;' | wc -l`
   isSnmpComune=`echo $cause | grep 'rocommunity:comune:' | wc -l`
   isSnmpNotConfigured=`echo $cause | grep ';SnmpNotConfigured;' | wc -l`
   isSnmpService=`echo $cause | grep 'snmpd.service' | wc -l`
   isApt=`echo $cause | grep ';/usr/bin/apt' | wc -l`
   isYum=`echo $cause | grep ';/usr/bin/yum' | wc -l`
   isDnf=`echo $cause | grep ';/usr/bin/dnf' | wc -l`
   cmds="skip" 
   if [ $isNotSnmpInstalled -eq 1 -a $isSnmpComune -eq 1 ];then
      echo "DEBUG: $ip: SnmpdNotInstalled but snmpConfigured! skipping" >>$out
      echo "DEBUG: $ip: SnmpdNotInstalled but snmpConfigured! skipping" 
      continue;
   fi 
   if [ $isNotSnmpInstalled -eq 1 -a $isApt -eq 1 ];then
       cmds="$installapt,$snmpdapt,$restart"
       rootcmds="$rootinstallapt,$rootsnmpdapt,$rootrestart"
   fi
   if [ $isNotSnmpInstalled -eq 0 -a $isApt -eq 1 ];then
       if [ $isSnmpService -eq 1 -a $isSnmpComune -eq 1 ];then 
          cmds="$restart"
          rootcmds="$rootrestart"
       fi
       if [ $isSnmpService -eq 1 -a $isSnmpNotConfigured -eq 1 ];then 
          cmds="$snmpdapt,$restart"
          rootcmds="$rootsnmpdapt,$rootrestart"
       fi
       if [ $isSnmpService -eq 0 -a $isSnmpComune -eq 1 ];then 
          cmds="$fixstart"
          rootcmds="$rootfixstart"
       fi
       if [ $isSnmpService -eq 0 -a $isSnmpNotConfigured -eq 1 ];then 
          cmds="$snmpdapt,$fixstart"
          rootcmds="$rootsnmpdapt,$rootfixstart"
       fi
   fi
   if [ $isNotSnmpInstalled -eq 1 -a $isYum -eq 1 ];then
       cmds="$installyum,$snmpdyum,$start"
       rootcmds="$rootinstallyum,$rootsnmpdyum,$rootstart"
   fi
   if [ $isNotSnmpInstalled -eq 0 -a $isYum -eq 1 ];then
       if [ $isSnmpComune -eq 1 ];then 
          cmds="$restart"
          rootcmds="$rootrestart"
       fi
       if [ $isSnmpNotConfigured -eq 1 ];then 
          cmds="$snmpyum,$restart"
          rootcmds="$snmpyum,$rootrestart"
       fi
   fi
   if [ $isNotSnmpInstalled -eq 1 -a $isDnf -eq 1 ];then
       cmds="$installdnf,$snmpddnf,$start"
       rootcmds="$rootinstalldnf,$rootsnmpddnfcmds,$rootstart"
   fi
   if [ "0$cmds" = "0skip" ];then
      echo "$ip,Skip" >> $out
      echo "DEBUG: $ip,Skip"
      continue
   fi
     
   commands=$cmds
   isuserroot=`grep "$ip" $cloginrc | grep username | grep root | sed 1q | wc -l`
   if [ $isuserroot -eq 1 ];then
        commands=$rootcmds
   fi
   echo "DEBUG: $commands"
   $sshExec -c "$commands" $ip >> $outdir/$ip.out
done
# update opennms the configuration
grep ',KO,' $in | while read line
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
