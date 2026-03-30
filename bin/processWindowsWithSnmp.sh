#!/bin/bash
sql=/home/tecnico/snmpProject/sql/updatewindows.sql
log=/home/tecnico/snmpProject/logs/updatewindows`date +"%Y-%m-%d"`.log
echo "DEBUG: $0" >> $log
if [ -f $sql ];then
    rm $sql
fi
psql --csv -t -U opennms -h 10.63.20.216 -c "select node.nodeid, node.nodesysdescription from node where nodesysoid like '.1.3.6.1.4.1.311.1.1.3.%';" | while read line 
do nodeid=`echo $line | cut -d',' -f1`
   os=`echo $line | awk -F'Software: ' '{print $2}'`
   echo "UPDATE node set operatingsystem='$os' where nodeid=$nodeid;" >> $sql 
   echo "DEBUG: UPDATE node set operatingsystem='$os' where nodeid=$nodeid;" >> $log
done
psql -U opennms -h 10.63.20.216 < $sql >>$log 2>&1
