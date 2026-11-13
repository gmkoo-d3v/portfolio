#!/bin/zsh
# 측정용 백엔드 스택: auth(8081, amapill_db_n1) · core(8082, mydb_n1) · gateway(8080). 프론트 버전만 바꿔가며 측정
S=${0:a:h}
java -jar $S/auth-service-1.0.0.jar --spring.profiles.active=dev \
  '--spring.datasource.url=jdbc:mysql://localhost:3306/amapill_db_n1?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC' \
  --spring.kafka.bootstrap-servers=localhost:9094 > $S/auth.log 2>&1 &
SPRING_DATASOURCE_URL='jdbc:mysql://localhost:3306/mydb_n1?serverTimezone=Asia/Seoul&characterEncoding=UTF-8' \
SPRING_KAFKA_BOOTSTRAP_SERVERS=localhost:9094 \
java -jar $S/spring-boot-0.0.1-SNAPSHOT.jar --server.port=8082 > $S/core.log 2>&1 &
java -jar $S/spring-cloud-api-gateway-1.0.0.jar --spring.profiles.active=dev --spring.kafka.bootstrap-servers=localhost:9094 > $S/gateway.log 2>&1 &
wait
