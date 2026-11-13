-- user 24(측정 어르신): 처방전 4, 약 10, 약당 스케줄 3(08/13/19시), 최근 14일 로그(오늘 포함) = 420건, 과거분은 약 80% 복용 완료
SET @u=24;
INSERT INTO prescriptions(id,user_id,pharmacy_name,start_date,end_date,active) VALUES
 (92001,@u,'DASH-A','2026-10-01','2026-12-31',1),(92002,@u,'DASH-B','2026-10-01','2026-12-31',1),
 (92003,@u,'DASH-C','2026-10-01','2026-12-31',1),(92004,@u,'DASH-D','2026-10-01','2026-12-31',1);
INSERT INTO medications(id,user_id,prescription_id,name,start_date,end_date,frequency,active)
 SELECT 92100+n,@u,CASE WHEN n<=3 THEN 92001 WHEN n<=6 THEN 92002 WHEN n<=8 THEN 92003 ELSE 92004 END,
        CONCAT('dash-med-',LPAD(n,2,'0')),'2026-10-01','2026-12-31',3,1
 FROM (SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
       UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) x;
INSERT INTO medication_schedules(medication_id,time,days_of_week,active)
 SELECT m.id,t.tm,'MON,TUE,WED,THU,FRI,SAT,SUN',1 FROM medications m
 JOIN (SELECT '08:00:00' tm UNION ALL SELECT '13:00:00' UNION ALL SELECT '19:00:00') t WHERE m.user_id=@u;
INSERT INTO medication_logs(medication_id,medication_schedule_id,user_id,scheduled_time,completed,completed_time)
 SELECT s.medication_id,s.id,@u,TIMESTAMP(DATE_SUB(CURDATE(),INTERVAL d.k DAY),s.time),
        IF(d.k>0 AND MOD(s.id+d.k,5)<>0,1,0),
        IF(d.k>0 AND MOD(s.id+d.k,5)<>0,TIMESTAMP(DATE_SUB(CURDATE(),INTERVAL d.k DAY),s.time),NULL)
 FROM medication_schedules s JOIN medications m ON m.id=s.medication_id AND m.user_id=@u
 JOIN (SELECT 0 k UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
       UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13) d;
SELECT (SELECT COUNT(*) FROM medications WHERE user_id=@u) M,(SELECT COUNT(*) FROM medication_logs WHERE user_id=@u) L,
       (SELECT SUM(completed) FROM medication_logs WHERE user_id=@u) done_cnt;
