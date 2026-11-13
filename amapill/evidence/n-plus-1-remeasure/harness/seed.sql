-- user 9001: 처방전 4개, 약 10개(3/3/2/2), 약마다 스케줄 3개(08/13/19시), 3일치 로그 = 90개
SET @u=9001;
INSERT INTO prescriptions(id,user_id,pharmacy_name,start_date,end_date,active) VALUES
 (90001,@u,'N1-A','2025-12-01','2026-12-31',1),(90002,@u,'N1-B','2025-12-01','2026-12-31',1),
 (90003,@u,'N1-C','2025-12-01','2026-12-31',1),(90004,@u,'N1-D','2025-12-01','2026-12-31',1);
INSERT INTO medications(id,user_id,prescription_id,name,start_date,end_date,frequency,active) VALUES
 (90101,@u,90001,'n1-med-01','2025-12-01','2026-12-31',3,1),(90102,@u,90001,'n1-med-02','2025-12-01','2026-12-31',3,1),
 (90103,@u,90001,'n1-med-03','2025-12-01','2026-12-31',3,1),(90104,@u,90002,'n1-med-04','2025-12-01','2026-12-31',3,1),
 (90105,@u,90002,'n1-med-05','2025-12-01','2026-12-31',3,1),(90106,@u,90002,'n1-med-06','2025-12-01','2026-12-31',3,1),
 (90107,@u,90003,'n1-med-07','2025-12-01','2026-12-31',3,1),(90108,@u,90003,'n1-med-08','2025-12-01','2026-12-31',3,1),
 (90109,@u,90004,'n1-med-09','2025-12-01','2026-12-31',3,1),(90110,@u,90004,'n1-med-10','2025-12-01','2026-12-31',3,1);
INSERT INTO medication_schedules(medication_id,time,days_of_week,active)
 SELECT m.id,t.tm,'MON,TUE,WED,THU,FRI,SAT,SUN',1 FROM medications m
 JOIN (SELECT '08:00:00' tm UNION ALL SELECT '13:00:00' UNION ALL SELECT '19:00:00') t WHERE m.user_id=@u;
INSERT INTO medication_logs(medication_id,medication_schedule_id,user_id,scheduled_time,completed)
 SELECT s.medication_id,s.id,@u,TIMESTAMP(d.dt,s.time),0 FROM medication_schedules s
 JOIN medications m ON m.id=s.medication_id AND m.user_id=@u
 JOIN (SELECT DATE('2025-12-15') dt UNION ALL SELECT '2025-12-16' UNION ALL SELECT '2025-12-17') d;
SELECT (SELECT COUNT(*) FROM prescriptions WHERE user_id=@u) P,(SELECT COUNT(*) FROM medications WHERE user_id=@u) M,
 (SELECT COUNT(*) FROM medication_schedules s JOIN medications m ON m.id=s.medication_id WHERE m.user_id=@u) S,
 (SELECT COUNT(*) FROM medication_logs WHERE user_id=@u) L;
