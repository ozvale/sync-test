#!/bin/bash

model=openlibing-framework
maxHeapMem=1400m
initHeapMem=1400m
cmsIof=75
app=/opt/app/openlibing/openlibing-framework-1.0.jar

echo "app=$app"

umask 0027

SPRINGBOOT_USAGE="Usage: $0 {\e[00;32mstart\e[00m|\e[00;31mstop\e[00m|\e[00;31mkill\e[00m|\e[00;32mstatus\e[00;31mrestart\e[00m}"

JVM_OPTS="-Xms${initHeapMem} -Xmx${maxHeapMem} -XX:NewRatio=3"

RASP_OPTS="-javaagent:/opt/app/openlibing/rasp/rasp.jar"

JVM_PERFORMANCE_OPTS="-Djava.awt.headless=true \
                      -XX:-OmitStackTraceInFastThrow
                      -XX:CMSInitiatingOccupancyFraction=${cmsIof}
                      -XX:+CMSScavengeBeforeRemark"

springboot_pid(){
        echo $(ps -fe | grep "$app" | grep -v grep | tr -s " " | cut -d" " -f2)
}

start(){
  pid=$(springboot_pid)
  if [ -n "$pid" ]; then
    echo -e "spring4$model is already running (pid : $pid)"
    echo -e "Starting already----------------------"
  else
    # start app
    echo -e "Starting spring4$model"
    # 检查设置是否成功
    /opt/app/openlibing/jre/bin/java \
    $RASP_OPTS \
    -Dfile.encoding=UTF-8 \
    -Duser.timezone=Asia/Shanghai \
    -Dorg.apache.commons.jelly.tags.fmt.timeZone=Asia/Shanghai \
    -jar $app
    sleep 3
    status
  fi
  return 0
}


status(){
 pid=$(springboot_pid)
 if [ -n "$pid" ]; then
    echo -e "ok"
 else
    echo -e "spring4$model is not running"
    return 3
 fi
}

terminate(){
    echo -e "Terminating spring4$model"
    kill -9 $(springboot_pid)
}

stop(){
    pid=$(springboot_pid)
    if [ -n "$pid" ]; then
        echo -e "Terminating spring4$model"
        kill $(springboot_pid)

        let kwait=$SHUTDOWN_WAIT
        count=0
        until [$(ps -p $pid | grep -c $pid) = '0'] || [$count -gt $kwait]; do
            echo -n -e "\n\e[00;31mwaiting for processes to exit\e[00m"
            sleep 1
            let count=$count+1
        done
        if [ $count -gt $kwait ]; then
            echo -n -e "\n\e[00;31mkilling processes didn't stop after $SHUTDOWN_WAIT seconds\e[00m"
            terminate
        fi
    else
        echo -e "spring4$model is not running"
    fi

    return 0
}


case $1 in
start)
  start
  ;;
stop)
  stop
  ;;
restart)
  stop
  start
  ;;
status)
  status
  exit $?
  ;;
kill)
  terminate
  ;;
*)
  echo -e "please open start sh to see param"
  ;;
esac
exit 0