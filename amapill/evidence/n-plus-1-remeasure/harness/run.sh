#!/bin/zsh
# usage: run.sh <worktree> <label>
WT=$1; L=$2; S=${0:a:h}
SPRING_DATASOURCE_URL='jdbc:mysql://localhost:3306/mydb_n1?serverTimezone=Asia/Seoul&characterEncoding=UTF-8' \
SPRING_KAFKA_BOOTSTRAP_SERVERS=localhost:9094 \
java -jar $WT/build/libs/spring-boot-0.0.1-SNAPSHOT.jar --server.port=18082 \
  --mybatis.configuration.log-impl=org.apache.ibatis.logging.slf4j.Slf4jImpl \
  --logging.level.com.amapill.backend.domain.medication.infrastructure.persistence=DEBUG \
  '--logging.pattern.console=%d{HH:mm:ss.SSS}|%thread|%logger|%msg%n' > $S/$L.app.log 2>&1
