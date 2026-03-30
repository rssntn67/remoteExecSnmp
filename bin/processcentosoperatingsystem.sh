#! /bin/bash
grep -i centos ../csv/all.csv  | while read line
do ip=`echo $line | cut -d";" -f 2`
   hn=`echo $line | cut -d";" -f 1`
   so=`echo $line | cut -d";" -f 3`
   n=`grep -i centos ../out/centos.version/$ip.out| tail -1 |grep -vi error | grep -vi centos-release |wc -l`
   if [ $n -eq 1 ]
   then version=`grep -i centos ../out/centos.version/$ip.out| tail -1 | sed -e "s/\s*$//"`
        echo "update node set operatingsystem='$version' where nodelabel='$hn';"
   fi 
done
