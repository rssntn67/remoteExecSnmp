#!/bin/bash
ip=$1
tcommunity=$2
# getConfiguration
snmpGet=/home/tecnico/snmpProject/bin/getOnmsSnmpConfig.sh
osnmpconfig=``
ocommunity=`echo $osnmpconfig | awk -F'<readCommunity>' '{print $2}' | awk -F'</readCommunity>' '{print $1}'`
oversion=`echo $osnmpconfig | awk -F'<version>' '{print $2}' | awk -F'</version>' '{print $1}'`
echo "INFO: $0: found: $ip $oversion $ocommunity"
if [ "$ocommunity" = "$tcommunity" -a "$oversion" = "v2c" ];then 
  echo "INFO: $0: actual: $ip $oversion $ocommunity"
  continue
fi
# PUT configuration
snmpconfig=`curl -s -u admin:"COdiMI2019!" -X PUT -H "Content-Type: application/xml" -H "Accept: application/xml" -d "<snmp-info><community>$tcommunity</community><port>161</port><retries>1</retries><timeout>3000</timeout><version>v2c</version></snmp-info>" http://10.63.10.129:8980/opennms/rest/snmpConfig/$ip`
# Verify
snmpconfig=`curl -s -u admin:"COdiMI2019!" "http://10.63.10.129:8980/opennms/rest/snmpConfig/$ip"`
community=`echo $snmpconfig | awk -F'<readCommunity>' '{print $2}' | awk -F'</readCommunity>' '{print $1}'`
version=`echo $snmpconfig | awk -F'<version>' '{print $2}' | awk -F'</version>' '{print $1}'`
echo "INFO: $0: actual: $ip $version $community"
