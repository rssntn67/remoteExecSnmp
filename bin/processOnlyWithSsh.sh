#!/bin/bash
sql=/home/tecnico/snmpProject/sql/updateonly.sql
outdir=/home/tecnico/snmpProject/out
sshexec=/home/tecnico/snmpProject/bin/sshexec
log=/home/tecnico/snmpProject/logs/updateonly`date +"%Y-%m-%d"`.log
echo "INFO: `date`: starting $0" >> $log
if [ -f $sql ];then
    rm $sql
fi
psql --csv -t -U opennms -h 10.63.20.216 -c "select distinct nodeid,ipaddr from node_ip_services where servicename='SSH' and issnmpprimary='P' AND nodesysoid is null  order by nodeid;" | while read line 
do nodeid=`echo $line | cut -d',' -f1`
   ipaddr=`echo $line | cut -d',' -f2`
   out=$outdir/$nodeid.out
   #$sshexec -c "lsb_release -d,cat /etc/os-release,cat /etc/redhat-release" $ipaddr > $out
   os=`grep PRETTY_NAME $out | awk -F'=' '{print $2}' | sed -e "s/\"//g" | sed -e "s/\r//g" | sed -e "s/ *$//g"`
   if [ x"$os" == x ];then
       	os=`grep Description $out | awk -F':' '{print $2}' | sed 's/^[ \t]*//' | sed -e "s/\r//g"`
        if [ x"$os" == x ];then
       	     os=`tail -2 $out | sed 1q | sed -e "s/\r//g" | sed -e "s/ *$//g"`
        else
             echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $sql
             echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $log
             continue
        fi
   else
     echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $sql
     echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $log
     continue
   fi
   if [ x"$os" == x ];then
      echo "WARN: $nodeid:$ipaddr skipping. No os found. Probably permission denied" >> $log
      continue
   fi
   pd=`echo $os |grep 'Permission denied' | wc -l`
   if [ $pd -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. Permission Denied" >> $log
      continue
   fi
   to=`echo $os | grep 'ConnectTimeout' | wc -l`
   if [ $to -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. ConnectTimeout" >> $log
      continue
   fi
   no=`echo $os | grep 'No such file or directory' | wc -l`
   if [ $no -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. No such file or directory" >> $log
      continue
   fi
   tm=`echo $os | grep 'Too many authentication failures' | wc -l`
   if [ $tm -gt 0 ];then
      echo "WARN: $nodeid:$ipaddr skipping. Too many authentication failures" >> $log
      continue
   fi
   echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $sql
   echo "UPDATE node SET operatingsystem='$os' where nodeid=$nodeid;" >> $log
done
psql -U opennms -h 10.63.20.216 < $sql  >>$log 2>&1
echo "INFO: `date`: stopping $0" >> $log
