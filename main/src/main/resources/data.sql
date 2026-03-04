-- ============================================================
-- PMS Sample Data
-- 모든 ENUM 값 및 상태 전이 케이스를 포함한 예시 데이터
-- ============================================================

-- ============================================================
-- edge_devices
-- device_status: ACTIVE / INACTIVE / MAINTENANCE
-- ============================================================
INSERT INTO edge_devices (id, device_code, status, registered_at, last_seen_at, metadata)
VALUES
    -- ACTIVE: 정상 운영 중인 탐측 차량
    ('00000001-0000-0000-0000-000000000001',
     'DEV-SEOUL-001',
     'ACTIVE',
     '2025-01-10 09:00:00+09',
     '2026-03-05 08:30:00+09',
     '{"vehicle_plate": "서울12가3456", "model": "PMS-Sensor-v2", "firmware": "2.3.1"}'),

    -- INACTIVE: 비활성 (장기 미가동)
    ('00000001-0000-0000-0000-000000000002',
     'DEV-BUSAN-001',
     'INACTIVE',
     '2024-06-15 10:00:00+09',
     '2025-12-01 17:00:00+09',
     '{"vehicle_plate": "부산34나7890", "model": "PMS-Sensor-v1", "firmware": "1.9.0"}'),

    -- MAINTENANCE: 점검 중
    ('00000001-0000-0000-0000-000000000003',
     'DEV-DAEGU-001',
     'MAINTENANCE',
     '2024-09-20 09:00:00+09',
     '2026-02-20 14:00:00+09',
     '{"vehicle_plate": "대구56다1234", "model": "PMS-Sensor-v2", "firmware": "2.3.0", "maintenance_reason": "센서 교체"}');


-- ============================================================
-- road_segments
-- road_type: HIGHWAY / NATIONAL / LOCAL / CITY
-- ============================================================
INSERT INTO road_segments (id, segment_code, name, road_type, geom, length_meters)
VALUES
    -- HIGHWAY: 경부고속도로 오산-천안 구간
    ('00000002-0000-0000-0000-000000000001',
     'HW-001-OSN-CHN',
     '경부고속도로 오산-천안 구간',
     'HIGHWAY',
     ST_GeomFromText('LINESTRING(127.01 37.10, 127.02 37.14, 127.04 37.18, 127.05 37.22)', 4326),
     14200.00),

    -- NATIONAL: 1번 국도 수원-안양 구간
    ('00000002-0000-0000-0000-000000000002',
     'NR-001-SWN-AY',
     '1번 국도 수원-안양 구간',
     'NATIONAL',
     ST_GeomFromText('LINESTRING(127.00 37.27, 126.99 37.32, 126.98 37.37)', 4326),
     9800.00),

    -- LOCAL: 지방도 317호선 경기 광주 구간
    ('00000002-0000-0000-0000-000000000003',
     'LR-317-GJ-SEC1',
     '지방도 317호선 광주 1구간',
     'LOCAL',
     ST_GeomFromText('LINESTRING(127.25 37.43, 127.27 37.45, 127.29 37.47)', 4326),
     5300.00),

    -- CITY: 강남대로 강남구 구간
    ('00000002-0000-0000-0000-000000000004',
     'CT-GANGNAM-001',
     '강남대로 강남구 구간',
     'CITY',
     ST_GeomFromText('LINESTRING(127.027 37.495, 127.028 37.505, 127.029 37.515)', 4326),
     2200.00);


-- ============================================================
-- inbox_events
-- inbox_status: PENDING / PROCESSING / PROCESSED / FAILED
-- ============================================================
INSERT INTO inbox_events (id, idempotency_key, topic, partition, kafka_offset, payload, status, retry_count, error_message, processed_at)
VALUES
    -- PROCESSED: 정상 처리 완료 (inspection_events와 1:1 대응)
    ('00000003-0000-0000-0000-000000000001',
     'e1000000-0000-0000-0000-000000000001',
     'inspection-events', 0, 1001,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-01T09:10:00+09:00","lat":37.12,"lon":127.02,"defect_type":"POTHOLE","grade":"GRADE_1","confidence":0.9721}',
     'PROCESSED', 0, NULL, '2026-03-01 09:10:05+09'),

    ('00000003-0000-0000-0000-000000000002',
     'e1000000-0000-0000-0000-000000000002',
     'inspection-events', 0, 1002,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-01T10:20:00+09:00","lat":37.29,"lon":126.99,"defect_type":"CRACK","grade":"GRADE_2","confidence":0.8134}',
     'PROCESSED', 0, NULL, '2026-03-01 10:20:04+09'),

    ('00000003-0000-0000-0000-000000000003',
     'e1000000-0000-0000-0000-000000000003',
     'inspection-events', 1, 501,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-01T11:05:00+09:00","lat":37.44,"lon":127.26,"defect_type":"SUBSIDENCE","grade":"GRADE_3","confidence":0.6580}',
     'PROCESSED', 0, NULL, '2026-03-01 11:05:06+09'),

    ('00000003-0000-0000-0000-000000000004',
     'e1000000-0000-0000-0000-000000000004',
     'inspection-events', 0, 1003,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-02T08:45:00+09:00","lat":37.50,"lon":127.028,"defect_type":null,"grade":null,"confidence":0.9900}',
     'PROCESSED', 0, NULL, '2026-03-02 08:45:03+09'),

    ('00000003-0000-0000-0000-000000000005',
     'e1000000-0000-0000-0000-000000000005',
     'inspection-events', 0, 1004,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-03T14:30:00+09:00","lat":37.15,"lon":127.03,"defect_type":"RUTTING","grade":"GRADE_1","confidence":0.8857}',
     'PROCESSED', 0, NULL, '2026-03-03 14:30:08+09'),

    ('00000003-0000-0000-0000-000000000006',
     'e1000000-0000-0000-0000-000000000006',
     'inspection-events', 1, 502,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-04T09:00:00+09:00","lat":37.33,"lon":126.98,"defect_type":"RAVELING","grade":"GRADE_2","confidence":0.7423}',
     'PROCESSED', 0, NULL, '2026-03-04 09:00:05+09'),

    ('00000003-0000-0000-0000-000000000007',
     'e1000000-0000-0000-0000-000000000007',
     'inspection-events', 0, 1005,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-04T16:00:00+09:00","lat":37.46,"lon":127.28,"defect_type":"OTHER","grade":"GRADE_3","confidence":0.5210}',
     'PROCESSED', 0, NULL, '2026-03-04 16:00:07+09'),

    -- PROCESSED: 중복 idempotency_key로 재수신 → DUPLICATED inspection_event 생성
    ('00000003-0000-0000-0000-000000000008',
     'e1000000-0000-0000-0000-000000000008',
     'inspection-events', 0, 1006,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-05T07:55:00+09:00","lat":37.12,"lon":127.02,"defect_type":"POTHOLE","grade":"GRADE_1","confidence":0.9721}',
     'PROCESSED', 0, NULL, '2026-03-05 07:55:04+09'),

    -- PENDING: 수신 완료, 처리 대기 중
    ('00000003-0000-0000-0000-000000000009',
     'e1000000-0000-0000-0000-000000000009',
     'inspection-events', 2, 201,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-05T08:00:00+09:00","lat":37.51,"lon":127.029,"defect_type":"CRACK","grade":"GRADE_2","confidence":0.7900}',
     'PENDING', 0, NULL, NULL),

    -- PROCESSING: 현재 처리 중 (분산 환경에서 다른 인스턴스가 처리 중)
    ('00000003-0000-0000-0000-000000000010',
     'e1000000-0000-0000-0000-000000000010',
     'inspection-events', 2, 202,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-05T08:10:00+09:00","lat":37.20,"lon":127.04,"defect_type":"CRACK","grade":"GRADE_1","confidence":0.9100}',
     'PROCESSING', 0, NULL, NULL),

    -- FAILED: 처리 실패 (retry_count 초과, DLQ 처리 대상)
    ('00000003-0000-0000-0000-000000000011',
     'e1000000-0000-0000-0000-000000000011',
     'inspection-events', 1, 503,
     '{"device_code":"DEV-SEOUL-001","detected_at":"2026-03-04T22:00:00+09:00","lat":37.47,"lon":127.27,"defect_type":"CRACK","grade":"GRADE_1","confidence":0.8800}',
     'FAILED', 3, 'Road segment mapping failed: no segment found within 100m of given coordinates', NULL);


-- ============================================================
-- inspection_events
-- inspection_grade: GRADE_1 / GRADE_2 / GRADE_3 / NULL(정상)
-- defect_type: CRACK / POTHOLE / SUBSIDENCE / RUTTING / RAVELING / OTHER / NULL(정상)
-- event_status: RECEIVED / PROCESSING / PROCESSED / DUPLICATED
-- ============================================================
INSERT INTO inspection_events (id, inbox_event_id, device_id, road_segment_id, grade, defect_type, confidence_score, location, sensor_data, image_url, detected_at, received_at, status)
VALUES
    -- GRADE_1 + POTHOLE, PROCESSED (조치 완료)
    ('00000004-0000-0000-0000-000000000001',
     '00000003-0000-0000-0000-000000000001',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000001',
     'GRADE_1', 'POTHOLE', 0.9721,
     ST_GeomFromText('POINT(127.02 37.12)', 4326),
     '{"accel_x": 2.31, "accel_y": 0.12, "accel_z": -9.91, "vibration_rms": 1.87, "speed_kmh": 72}',
     NULL,
     '2026-03-01 09:10:00+09', '2026-03-01 09:10:01+09',
     'PROCESSED'),

    -- GRADE_2 + CRACK, PROCESSED
    ('00000004-0000-0000-0000-000000000002',
     '00000003-0000-0000-0000-000000000002',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000002',
     'GRADE_2', 'CRACK', 0.8134,
     ST_GeomFromText('POINT(126.99 37.29)', 4326),
     '{"accel_x": 0.45, "accel_y": 0.08, "accel_z": -9.81, "vibration_rms": 0.43, "speed_kmh": 55}',
     NULL,
     '2026-03-01 10:20:00+09', '2026-03-01 10:20:01+09',
     'PROCESSED'),

    -- GRADE_3 + SUBSIDENCE, PROCESSED
    ('00000004-0000-0000-0000-000000000003',
     '00000003-0000-0000-0000-000000000003',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000003',
     'GRADE_3', 'SUBSIDENCE', 0.6580,
     ST_GeomFromText('POINT(127.26 37.44)', 4326),
     '{"accel_x": 0.21, "accel_y": 0.05, "accel_z": -9.78, "vibration_rms": 0.28, "speed_kmh": 40}',
     NULL,
     '2026-03-01 11:05:00+09', '2026-03-01 11:05:02+09',
     'PROCESSED'),

    -- NULL grade (정상 판정, 이상 없음) + NULL defect_type
    ('00000004-0000-0000-0000-000000000004',
     '00000003-0000-0000-0000-000000000004',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000004',
     NULL, NULL, 0.9900,
     ST_GeomFromText('POINT(127.028 37.50)', 4326),
     '{"accel_x": 0.02, "accel_y": 0.01, "accel_z": -9.80, "vibration_rms": 0.05, "speed_kmh": 30}',
     NULL,
     '2026-03-02 08:45:00+09', '2026-03-02 08:45:01+09',
     'PROCESSED'),

    -- GRADE_1 + RUTTING, PROCESSING (처리 중)
    ('00000004-0000-0000-0000-000000000005',
     '00000003-0000-0000-0000-000000000005',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000001',
     'GRADE_1', 'RUTTING', 0.8857,
     ST_GeomFromText('POINT(127.03 37.15)', 4326),
     '{"accel_x": 1.65, "accel_y": 0.22, "accel_z": -9.85, "vibration_rms": 1.21, "speed_kmh": 68}',
     'https://storage.example.com/images/insp-005.jpg',
     '2026-03-03 14:30:00+09', '2026-03-03 14:30:02+09',
     'PROCESSING'),

    -- GRADE_2 + RAVELING, RECEIVED (방금 수신됨)
    ('00000004-0000-0000-0000-000000000006',
     '00000003-0000-0000-0000-000000000006',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000002',
     'GRADE_2', 'RAVELING', 0.7423,
     ST_GeomFromText('POINT(126.98 37.33)', 4326),
     '{"accel_x": 0.38, "accel_y": 0.11, "accel_z": -9.82, "vibration_rms": 0.35, "speed_kmh": 50}',
     NULL,
     '2026-03-04 09:00:00+09', '2026-03-04 09:00:01+09',
     'RECEIVED'),

    -- GRADE_3 + OTHER, RECEIVED
    ('00000004-0000-0000-0000-000000000007',
     '00000003-0000-0000-0000-000000000007',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000003',
     'GRADE_3', 'OTHER', 0.5210,
     ST_GeomFromText('POINT(127.28 37.46)', 4326),
     '{"accel_x": 0.15, "accel_y": 0.04, "accel_z": -9.79, "vibration_rms": 0.19, "speed_kmh": 38}',
     NULL,
     '2026-03-04 16:00:00+09', '2026-03-04 16:00:01+09',
     'RECEIVED'),

    -- GRADE_1 + POTHOLE, DUPLICATED (멱등키 중복 감지 - insp-001과 동일 사건 재수신)
    ('00000004-0000-0000-0000-000000000008',
     '00000003-0000-0000-0000-000000000008',
     '00000001-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000001',
     'GRADE_1', 'POTHOLE', 0.9721,
     ST_GeomFromText('POINT(127.02 37.12)', 4326),
     '{"accel_x": 2.31, "accel_y": 0.12, "accel_z": -9.91, "vibration_rms": 1.87, "speed_kmh": 72}',
     NULL,
     '2026-03-05 07:55:00+09', '2026-03-05 07:55:01+09',
     'DUPLICATED');


-- ============================================================
-- pavement_conditions
-- condition_grade: EXCELLENT / GOOD / FAIR / POOR / VERY_POOR
-- assessment_method: AI_AUTOMATED / MANUAL / COMBINED
-- ============================================================
INSERT INTO pavement_conditions (id, road_segment_id, pci_score, condition_grade, assessment_method, assessed_at, notes)
VALUES
    -- seg-1 과거 상태: GOOD (AI 평가)
    ('00000005-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000001',
     73.50, 'GOOD', 'AI_AUTOMATED',
     '2025-06-01 10:00:00+09',
     'AI 정기 평가. 전반적으로 양호하나 일부 구간 균열 징후'),

    -- seg-1 악화: VERY_POOR (AI + 수동 복합 평가) → 공사 트리거
    ('00000005-0000-0000-0000-000000000002',
     '00000002-0000-0000-0000-000000000001',
     32.80, 'VERY_POOR', 'COMBINED',
     '2026-02-15 14:00:00+09',
     'GRADE_1 포트홀 다수 탐측 후 현장 수동 확인 병행. 즉각 재포장 필요'),

    -- seg-1 복구 후: EXCELLENT (현장 수동 평가)
    ('00000005-0000-0000-0000-000000000003',
     '00000002-0000-0000-0000-000000000001',
     91.20, 'EXCELLENT', 'MANUAL',
     '2026-03-01 09:00:00+09',
     '재포장 완료 후 현장 직접 평가. 상태 우수'),

    -- seg-2: FAIR (AI 자동 평가)
    ('00000005-0000-0000-0000-000000000004',
     '00000002-0000-0000-0000-000000000002',
     61.00, 'FAIR', 'AI_AUTOMATED',
     '2026-02-20 11:00:00+09',
     '균열 실링 작업 예정 구간. 모니터링 지속 필요'),

    -- seg-3: POOR (AI 자동 평가)
    ('00000005-0000-0000-0000-000000000005',
     '00000002-0000-0000-0000-000000000003',
     47.30, 'POOR', 'AI_AUTOMATED',
     '2026-03-01 13:00:00+09',
     '침하 징후 탐측 구간. 추가 조사 필요'),

    -- seg-4: GOOD (복합 평가)
    ('00000005-0000-0000-0000-000000000006',
     '00000002-0000-0000-0000-000000000004',
     78.90, 'GOOD', 'COMBINED',
     '2026-02-28 15:00:00+09',
     '정기 점검. AI 평가 후 현장 확인 병행');


-- ============================================================
-- maintenance_records
-- maintenance_type: PATCHING / CRACK_SEALING / RESURFACING / RECONSTRUCTION / OTHER
-- maintenance_status: PENDING / SCHEDULED / IN_PROGRESS / COMPLETED / CANCELLED / FAILED
-- maintenance_priority: URGENT / HIGH / MEDIUM / LOW
-- ============================================================
INSERT INTO maintenance_records (id, road_segment_id, inspection_event_id, maintenance_type, status, priority, scheduled_at, started_at, completed_at, cost_krw, contractor, notes)
VALUES
    -- GRADE_1 포트홀 → RECONSTRUCTION / COMPLETED / URGENT
    ('00000006-0000-0000-0000-000000000001',
     '00000002-0000-0000-0000-000000000001',
     '00000004-0000-0000-0000-000000000001',
     'RECONSTRUCTION', 'COMPLETED', 'URGENT',
     '2026-03-02 08:00:00+09',
     '2026-03-02 09:00:00+09',
     '2026-03-04 18:00:00+09',
     48000000, '(주)도로복구전문', 'GRADE_1 포트홀 긴급 조치. 전면 재시공 완료'),

    -- GRADE_2 균열 → CRACK_SEALING / IN_PROGRESS / HIGH
    ('00000006-0000-0000-0000-000000000002',
     '00000002-0000-0000-0000-000000000002',
     '00000004-0000-0000-0000-000000000002',
     'CRACK_SEALING', 'IN_PROGRESS', 'HIGH',
     '2026-03-05 08:00:00+09',
     '2026-03-05 08:30:00+09',
     NULL,
     NULL, '한국도로보수(주)', '균열 실링 작업 진행 중'),

    -- GRADE_3 침하 → PATCHING / SCHEDULED / MEDIUM
    ('00000006-0000-0000-0000-000000000003',
     '00000002-0000-0000-0000-000000000003',
     '00000004-0000-0000-0000-000000000003',
     'PATCHING', 'SCHEDULED', 'MEDIUM',
     '2026-03-10 09:00:00+09',
     NULL, NULL,
     NULL, '지방도로관리공단', '추가 판단 후 패칭 보수 예정'),

    -- GRADE_1 러팅 → RESURFACING / CANCELLED / HIGH
    -- (긴급도 높은 인접 구간 작업 우선으로 취소 후 재배정 예정)
    ('00000006-0000-0000-0000-000000000004',
     '00000002-0000-0000-0000-000000000001',
     '00000004-0000-0000-0000-000000000005',
     'RESURFACING', 'CANCELLED', 'HIGH',
     '2026-03-06 08:00:00+09',
     NULL, NULL,
     NULL, NULL, '인접 구간 GRADE_1 작업 우선 배정으로 취소. 재일정 수립 필요'),

    -- 정기 점검 기반 (inspection_event_id 없음) → OTHER / PENDING / LOW
    ('00000006-0000-0000-0000-000000000005',
     '00000002-0000-0000-0000-000000000004',
     NULL,
     'OTHER', 'PENDING', 'LOW',
     NULL, NULL, NULL,
     NULL, NULL, '강남대로 정기 점검 계획 수립 중. 이벤트 트리거 없는 예방적 유지보수'),

    -- GRADE_2 골재탈리 → PATCHING / FAILED / URGENT
    -- (계약업체 부도로 작업 실패)
    ('00000006-0000-0000-0000-000000000006',
     '00000002-0000-0000-0000-000000000002',
     '00000004-0000-0000-0000-000000000006',
     'PATCHING', 'FAILED', 'URGENT',
     '2026-03-04 13:00:00+09',
     '2026-03-04 13:30:00+09',
     NULL,
     NULL, '(주)패칭서비스', '계약 업체 현장 미도착. 작업 실패 처리, 대체 업체 배정 필요');


-- ============================================================
-- alerts
-- alert_type: URGENT / MONITORING / NEED_JUDGEMENT / OTHER
-- alert_status: PENDING / SENT / ACKNOWLEDGED / RESOLVED
-- ============================================================
INSERT INTO alerts (id, inspection_event_id, alert_type, status, sent_at, acknowledged_at)
VALUES
    -- GRADE_1 포트홀 → URGENT / RESOLVED (조치 완료)
    ('00000007-0000-0000-0000-000000000001',
     '00000004-0000-0000-0000-000000000001',
     'URGENT', 'RESOLVED',
     '2026-03-01 09:10:10+09',
     '2026-03-01 09:12:00+09'),

    -- GRADE_2 균열 → MONITORING / ACKNOWLEDGED
    ('00000007-0000-0000-0000-000000000002',
     '00000004-0000-0000-0000-000000000002',
     'MONITORING', 'ACKNOWLEDGED',
     '2026-03-01 10:20:10+09',
     '2026-03-01 10:35:00+09'),

    -- GRADE_3 침하 → NEED_JUDGEMENT / SENT (담당자 미확인 상태)
    ('00000007-0000-0000-0000-000000000003',
     '00000004-0000-0000-0000-000000000003',
     'NEED_JUDGEMENT', 'SENT',
     '2026-03-01 11:05:10+09',
     NULL),

    -- GRADE_1 러팅 → URGENT / SENT
    ('00000007-0000-0000-0000-000000000004',
     '00000004-0000-0000-0000-000000000005',
     'URGENT', 'SENT',
     '2026-03-03 14:30:10+09',
     NULL),

    -- GRADE_2 골재탈리 → MONITORING / PENDING (아직 발송 전)
    ('00000007-0000-0000-0000-000000000005',
     '00000004-0000-0000-0000-000000000006',
     'MONITORING', 'PENDING',
     NULL, NULL),

    -- GRADE_3 기타 → NEED_JUDGEMENT / PENDING
    ('00000007-0000-0000-0000-000000000006',
     '00000004-0000-0000-0000-000000000007',
     'NEED_JUDGEMENT', 'PENDING',
     NULL, NULL),

    -- GRADE_3 기타 → OTHER / ACKNOWLEDGED
    -- (현장 확인 결과 도로 파손이 아닌 도로 표지판 문제로 분류 변경)
    ('00000007-0000-0000-0000-000000000007',
     '00000004-0000-0000-0000-000000000007',
     'OTHER', 'ACKNOWLEDGED',
     '2026-03-04 16:00:30+09',
     '2026-03-04 16:10:00+09');
