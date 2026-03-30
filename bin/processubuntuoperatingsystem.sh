#! /bin/bash
grep -i ubuntu ../csv/all.csv  | while read line
do ip=`echo $line | cut -d";" -f 2`
   hn=`echo $line | cut -d";" -f 1`
   so=`echo $line | cut -d";" -f 3`
   n=`grep 'Description:' ../out/ubuntu.version.$ip| wc -l`
   if [ $n -eq 0 ]
   then echo "no match found $hn $ip $so"
   fi 
done
