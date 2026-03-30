#! /bin/bash
if [ "0$1" = "0" ];then
   echo "usage $0 ip/hostname outdir"
   exit 1
fi
ip=$1
outdir=/home/tecnico/snmpProject/out/snmpConf
if ! [[ -d $outdir ]];then
  mkdir -p $outdir
fi
out=$outdir/$ip.snmp.xml
#
curl -s -u admin:"COdiMI2019!" "http://10.63.10.129:8980/opennms/rest/snmpConfig/$ip" > $out
snmpver=`awk -F'<version>' '{print $2}' $out | awk -F'</version>' '{print $1}'`
snmpcom=`awk -F'<readCommunity>' '{print $2}' $out | awk -F'</readCommunity>' '{print $1}'`
snmpnam=`awk -F'<securityName>' '{print $2}' $out | awk -F'</securityName>' '{print $1}'`
snmplev=`awk -F'<securityLevel>' '{print $2}'  $out| awk -F'</securityLevel>' '{print $1}'`
snmpprp=`awk -F'<privProtocol>' '{print $2}'  $out| awk -F'</privProtocol>' '{print $1}'`
snmpprt=`awk -F'<privPassPhrase>' '{print $2}'  $out| awk -F'</privPassPhrase>' '{print $1}'`
snmpaup=`awk -F'<authProtocol>' '{print $2}'  $out| awk -F'</authProtocol>' '{print $1}'`
snmpaut=`awk -F'<authPassPhrase>' '{print $2}'  $out| awk -F'</authPassPhrase>' '{print $1}'`

if [ "0$snmpver" = "0v3" -a "0$snmplev" = "03" ];then
   snmpcom="$snmpnam:$snmplev:$snmpprp:$snmpprt:$snmpaup:$snmpaut"
   snmpwalk -$snmpver  -l authPriv -u $snmpnam -a $snmpaup -A "$snmpaut"  -x $snmpprp -X "$snmpprt" $ip .1.3.6.1.2.1.25.1.1
else
   snmpwalk  -c $snmpcom -$snmpver $ip .1.3.6.1.2.1.25.1.1
fi
if [ $? -eq 0 ];then
        echo "$ip,$snmpcom,$snmpver,OK" 
        exit 0
fi
echo "$ip,$snmpcom,$snmpver,KO" 
exit 1
