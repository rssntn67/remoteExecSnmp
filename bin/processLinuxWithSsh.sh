#!/bin/bash
sql=/home/tecnico/snmpProject/sql/updatelinux.sql
sshexec=/home/tecnico/snmpProject/bin/sshexec
log=/home/tecnico/snmpProject/logs/updatelinux`date +"%Y-%m-%d"`.log
echo "INFO: `date`: starting $0" >> $log
if [ -f $sql ];then
    rm $sql
fi
psql --csv -t -U opennms -h 10.63.20.216 -c "select distinct nodeid,nodesysdescription,ipaddr from node_ip_services where servicename='SSH' and issnmpprimary='P' AND nodesysoid = '.1.3.6.1.4.1.8072.3.2.10' order by nodeid;" | while read line 
do nodeid=`echo $line | cut -d',' -f1`
   nodesysdescription=`echo $line | cut -d',' -f2`
   ipaddr=`echo $line | cut -d',' -f3`
   u=`echo $nodesysdescription | grep -i ubuntu | wc -l`
   if [ $u -eq 1 ];then
      os=`$sshexec -c "lsb_release -d" $ipaddr | grep Description | awk -F':' '{print $2}' | sed 's/^[ \t]*//' | sed -e "s/\r//g"`
      if [ x"$os" == x ];then
         echo "WARN: $nodeid:$ipaddr skipping. No output" >> $log
         continue
      fi
   else 
      uek=`echo $nodesysdescription | grep -i uek | wc -l`
      if [ $uek -eq 1 ];then
        os=`$sshexec -c "cat /etc/os-release" $ipaddr | grep PRETTY_NAME | awk -F'=' '{print $2}' | sed -e "s/\"//g" | sed -e "s/\r//g" | sed -e "s/ *$//g"`
      fi 
      if [ x"$os" == x ];then
        os=`$sshexec -c "cat /etc/redhat-release" $ipaddr | tail -2 | sed 1q | sed -e "s/\r//g" | sed -e "s/ *$//g"`
      fi
   fi
   pd=`echo $os | grep 'Permission denied' | wc -l`
   if [ $pd -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. Permission Denied" >> $log
      continue
   fi
   to=`echo $os | grep 'ConnectTimeout' | wc -l`
   if [ $to -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. ConnectTimeout" >> $log
      continue
   fi
   echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $sql
   echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $log
done
psql -U opennms -h 10.63.20.216 < $sql  >>$log 2>&1
echo "INFO: `date`: stopping $0" >> $log
