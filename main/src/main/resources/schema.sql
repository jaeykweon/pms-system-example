-- ============================================================
-- Drop (역순 의존성)
-- ============================================================
DROP TABLE IF EXISTS alerts CASCADE;
DROP TABLE IF EXISTS maintenance_records CASCADE;
DROP TABLE IF EXISTS pavement_conditions CASCADE;
DROP TABLE IF EXISTS inspection_events CASCADE;
DROP TABLE IF EXISTS inbox_events CASCADE;
DROP TABLE IF EXISTS road_segments CASCADE;
DROP TABLE IF EXISTS edge_devices CASCADE;

DROP TYPE IF EXISTS alert_status CASCADE;
DROP TYPE IF EXISTS alert_type CASCADE;
DROP TYPE IF EXISTS maintenance_priority CASCADE;
DROP TYPE IF EXISTS maintenance_status CASCADE;
DROP TYPE IF EXISTS maintenance_type CASCADE;
DROP TYPE IF EXISTS condition_grade CASCADE;
DROP TYPE IF EXISTS assessment_method CASCADE;
DROP TYPE IF EXISTS event_status CASCADE;
DROP TYPE IF EXISTS defect_type CASCADE;
DROP TYPE IF EXISTS inspection_grade CASCADE;
DROP TYPE IF EXISTS inbox_status CASCADE;
DROP TYPE IF EXISTS road_type CASCADE;
DROP TYPE IF EXISTS device_status CASCADE;

-- ============================================================
-- Extensions
-- ============================================================
CREATE EXTENSION IF NOT EXISTS postgis;

-- ============================================================
-- ENUM Types
-- ============================================================
CREATE TYPE device_status AS ENUM (
    'ACTIVE',
    'INACTIVE',
    'MAINTENANCE'
);

CREATE TYPE road_type AS ENUM (
    'HIGHWAY',      -- 고속도로
    'NATIONAL',     -- 국도
    'LOCAL',        -- 지방도
    'CITY'          -- 시도
);

CREATE TYPE inbox_status AS ENUM (
    'PENDING',      -- Kafka 메시지 수신 완료, 처리 대기
    'PROCESSING',   -- 처리 중 (동시 중복 처리 방지용)
    'PROCESSED',    -- 처리 완료
    'FAILED'        -- 처리 실패 (재시도 대상)
);

CREATE TYPE defect_type AS ENUM (
    'CRACK',        -- 균열
    'POTHOLE',      -- 포트홀
    'SUBSIDENCE',   -- 침하
    'RUTTING',      -- 바퀴자국
    'RAVELING',     -- 골재 탈리
    'OTHER'
);

CREATE TYPE event_status AS ENUM (
    'RECEIVED',
    'PROCESSING',
    'PROCESSED',
    'DUPLICATED'  -- 멱등키 중복 감지
);

CREATE TYPE assessment_method AS ENUM (
    'AI_AUTOMATED',
    'MANUAL',
    'COMBINED'
);

-- PCI(Pavement Condition Index) 기반 등급
CREATE TYPE condition_grade AS ENUM (
    'EXCELLENT',    -- 85~100
    'GOOD',         -- 70~84
    'FAIR',         -- 55~69
    'POOR',         -- 40~54
    'VERY_POOR'     -- 0~39
);

CREATE TYPE maintenance_type AS ENUM (
    'PATCHING',         -- 패칭 (부분 보수)
    'CRACK_SEALING',    -- 균열 실링
    'RESURFACING',      -- 재포장
    'RECONSTRUCTION',   -- 전면 재시공
    'OTHER'
);

CREATE TYPE maintenance_status AS ENUM (
    'PENDING',
    'SCHEDULED',
    'IN_PROGRESS',
    'COMPLETED',
    'CANCELLED',
    'FAILED'
);

CREATE TYPE maintenance_priority AS ENUM (
    'URGENT',   -- GRADE_1 대응
    'HIGH',     -- GRADE_2 대응
    'MEDIUM',   -- GRADE_3 대응
    'LOW'
);

CREATE TYPE alert_type AS ENUM (
    'URGENT',           -- GRADE_1: 긴급 알림
    'MONITORING',       -- GRADE_2: 주기적 모니터링
    'NEED_JUDGEMENT',   -- GRADE_3: 추가 데이터 수집 요청
    'OTHER'
);

CREATE TYPE alert_status AS ENUM (
    'PENDING', -- 알림 생성, 발송 대기
    'SENT', -- 알림 발송, 미 확인
    'ACKNOWLEDGED', -- 확인 됨
    'RESOLVED' -- 해결 됨
);

-- ============================================================
-- Tables
-- ============================================================

-- [edge_devices]
-- 도로 탐측을 수행하는 차량 탑재 엣지 디바이스를 관리하는 테이블.
-- 서버는 디바이스 단위로 데이터 수신 상태(last_seen_at)를 추적하여
-- 장시간 데이터가 오지 않는 경우 장애 감지에 활용할 수 있다.
-- metadata(JSONB)는 차량번호, 펌웨어 버전 등 디바이스별로 다를 수 있는
-- 부가정보를 스키마 변경 없이 수용하기 위해 사용한다.
CREATE TABLE edge_devices (
    id            UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
    device_code   VARCHAR(64)   NOT NULL UNIQUE,    -- 장비 고유 식별 코드
    status        device_status NOT NULL DEFAULT 'ACTIVE',
    registered_at TIMESTAMPTZ   NOT NULL DEFAULT now(),
    last_seen_at  TIMESTAMPTZ,
    metadata      JSONB,                            -- 차량번호, 모델명 등 부가정보
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at    TIMESTAMPTZ
);

CREATE INDEX idx_edge_devices_created_at ON edge_devices (created_at DESC);
CREATE INDEX idx_edge_devices_updated_at ON edge_devices (updated_at DESC);

-- [road_segments]
-- 관리 단위가 되는 도로 구간을 저장하는 테이블.
-- 도로 구간은 단순 좌표가 아닌 선형(LineString)으로 표현해야
-- 구간 길이 계산, 특정 반경 내 이벤트 조회(ST_DWithin),
-- 구간 교차 탐색(ST_Intersects) 등 공간 쿼리가 가능하다.
-- 좌표계는 GPS 표준인 WGS84(SRID 4326)를 사용한다.
-- segment_code는 국가 도로관리 시스템과의 연계를 고려한 외부 식별자다.
CREATE TABLE road_segments (
    id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    segment_code  VARCHAR(64) NOT NULL UNIQUE,      -- 도로관리번호
    name          VARCHAR(255) NOT NULL,
    road_type     road_type   NOT NULL,
    geom          GEOMETRY(LINESTRING, 4326) NOT NULL,  -- WGS84 선형 구간
    length_meters NUMERIC(10, 2),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at    TIMESTAMPTZ
);

CREATE INDEX idx_road_segments_geom       ON road_segments USING GIST (geom);
CREATE INDEX idx_road_segments_created_at ON road_segments (created_at DESC);
CREATE INDEX idx_road_segments_updated_at ON road_segments (updated_at DESC);

-- [inbox_events]
-- Kafka로부터 수신한 원시 메시지를 즉시 DB에 기록하는 인박스 패턴 테이블.
-- Kafka Consumer는 메시지를 받는 즉시 이 테이블에 INSERT하고 offset을 커밋한다.
-- 이후 별도 처리기가 PENDING 레코드를 폴링하여 도메인 로직(inspection_events 생성 등)을 수행한다.
-- 이 구조를 통해 두 가지 보장을 달성한다:
--   1. 메시지 유실 방지: Kafka에서 소비한 메시지는 반드시 DB에 기록된 후 처리된다.
--   2. 중복 처리 방지: idempotency_key UNIQUE 제약으로 동일 메시지의 재전송을 DB 레벨에서 차단한다.
--
-- status 전이: PENDING → PROCESSING → PROCESSED
--                                   ↘ FAILED (retry_count 초과 시 DLQ 처리 고려)
-- PROCESSING 상태는 다중 인스턴스 환경에서 동일 레코드가 동시에 처리되는 것을 방지한다.
-- retry_count와 error_message로 실패 원인 추적 및 재시도 횟수 제한을 관리한다.
CREATE TABLE inbox_events (
    id               UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    idempotency_key  UUID         NOT NULL UNIQUE,  -- 엣지 디바이스 생성 UUID (중복 수신 방지)
    topic            VARCHAR(255) NOT NULL,          -- Kafka topic
    partition        SMALLINT     NOT NULL,          -- Kafka partition
    kafka_offset     BIGINT       NOT NULL,          -- Kafka offset (이력 추적용)
    payload          JSONB        NOT NULL,          -- 원시 Kafka 메시지 페이로드
    status           inbox_status NOT NULL DEFAULT 'PENDING',
    retry_count      SMALLINT     NOT NULL DEFAULT 0,
    error_message    TEXT,                           -- 최근 실패 오류 메시지
    processed_at     TIMESTAMPTZ,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
    deleted_at       TIMESTAMPTZ
);

CREATE INDEX idx_inbox_events_status     ON inbox_events (status) WHERE status = 'PENDING';
CREATE INDEX idx_inbox_events_created_at ON inbox_events (created_at DESC);
CREATE INDEX idx_inbox_events_updated_at ON inbox_events (updated_at DESC);

-- [inspection_events]
-- inbox_events 처리 완료 후 생성되는 도메인 이벤트 테이블.
-- 이상 여부와 무관하게 모든 탐측 결과를 기록한다.
-- 중복 방지 책임은 inbox_events로 이관되었으며, 이 테이블은 순수하게
-- 탐측 도메인 데이터와 처리 상태만 관리한다.
--
-- grade / defect_type: NULL이면 정상(이상 없음)을 의미한다.
--   이상이 감지된 경우에만 값이 채워지며, 이 경우에 한해 alerts가 생성된다.
--
-- inbox_event_id: 어떤 Kafka 메시지로부터 생성됐는지 역추적할 수 있다.
--
-- detected_at vs received_at: 산간·터널 등 음영 지역에서 버퍼링된 데이터는
--   수신 시각(received_at)과 실제 탐측 시각(detected_at)이 크게 벌어질 수 있다.
--   두 필드를 분리하여 이벤트의 실제 발생 순서와 수신 순서를 독립적으로 관리한다.
--
-- road_segment_id: 엣지 디바이스는 GPS 좌표만 포함하여 전송한다.
--   서버가 location 기반 공간 쿼리(ST_DWithin)로 해당 도로 구간을 매핑하므로,
--   생성 직후에는 NULL이며 처리 완료 후 채워진다.
--
-- sensor_data(JSONB): 가속도, 진동, 속도 등 센서 데이터는 디바이스 모델에 따라
--   구조가 달라질 수 있으므로 스키마 변경 없이 수용 가능한 JSONB로 저장한다.
CREATE TABLE inspection_events (
    id               UUID              PRIMARY KEY DEFAULT gen_random_uuid(),
    inbox_event_id   UUID              NOT NULL REFERENCES inbox_events(id),
    device_id        UUID              NOT NULL REFERENCES edge_devices(id),
    road_segment_id  UUID              REFERENCES road_segments(id),  -- GPS 매핑 후 채워짐
    defect_type      defect_type,                                     -- NULL = 정상
    confidence_score NUMERIC(5, 4)     NOT NULL CHECK (confidence_score BETWEEN 0 AND 1),
    pci_score        NUMERIC(5, 2)     CHECK (pci_score BETWEEN 0 AND 100),  -- 탐측 시점 PCI 스코어 (엣지 디바이스 제공 시)
    location         GEOMETRY(POINT, 4326) NOT NULL,    -- 탐측 GPS 좌표
    sensor_data      JSONB             NOT NULL,         -- 가속도/진동 등 원시 센서 데이터
    image_url        TEXT,                              -- 이미지 업로드가 늦어져 먼저 데이터만 저장되는 상황 발생 가능
    detected_at      TIMESTAMPTZ       NOT NULL,         -- 엣지 탐측 시각 (버퍼링 고려)
    received_at      TIMESTAMPTZ       NOT NULL DEFAULT now(),  -- 서버 수신 시각
    status           event_status      NOT NULL DEFAULT 'RECEIVED',
    created_at       TIMESTAMPTZ       NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ       NOT NULL DEFAULT now(),
    deleted_at       TIMESTAMPTZ
);

CREATE INDEX idx_inspection_events_location    ON inspection_events USING GIST (location);
CREATE INDEX idx_inspection_events_detected_at ON inspection_events (detected_at DESC);
CREATE INDEX idx_inspection_events_inbox_id    ON inspection_events (inbox_event_id);
CREATE INDEX idx_inspection_events_device_id   ON inspection_events (device_id);
CREATE INDEX idx_inspection_events_segment_id  ON inspection_events (road_segment_id);
CREATE INDEX idx_inspection_events_created_at  ON inspection_events (created_at DESC);
CREATE INDEX idx_inspection_events_updated_at  ON inspection_events (updated_at DESC);

-- [pavement_conditions]
-- 도로 구간의 포장 상태를 PCI(Pavement Condition Index, 0~100) 기준으로 평가·기록하는 테이블.
-- 이벤트 테이블과 달리 구간(road_segment) 단위로 집계된 상태값을 시계열로 쌓는다.
-- 유지보수 조치 전후 PCI 변화를 비교함으로써 조치 효과를 정량적으로 검증할 수 있다.
-- (예: maintenance_records.completed_at 전후 assessed_at 기준 PCI 추이 비교)
-- assessment_method로 AI 자동 평가와 현장 수동 평가를 구분하여 신뢰도 관리에 활용한다.
CREATE TABLE pavement_conditions (
    id                UUID              PRIMARY KEY DEFAULT gen_random_uuid(),
    road_segment_id   UUID              NOT NULL REFERENCES road_segments(id),
    pci_score         NUMERIC(5, 2)     NOT NULL CHECK (pci_score BETWEEN 0 AND 100),
    condition_grade   condition_grade   NOT NULL,
    assessment_method assessment_method NOT NULL DEFAULT 'AI_AUTOMATED',
    assessed_at       TIMESTAMPTZ       NOT NULL DEFAULT now(),
    notes             TEXT,
    created_at        TIMESTAMPTZ       NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ       NOT NULL DEFAULT now(),
    deleted_at        TIMESTAMPTZ
);

-- 구간별 시계열 조회 최적화
CREATE INDEX idx_pavement_conditions_segment_assessed
    ON pavement_conditions (road_segment_id, assessed_at DESC);
CREATE INDEX idx_pavement_conditions_created_at ON pavement_conditions (created_at DESC);
CREATE INDEX idx_pavement_conditions_updated_at ON pavement_conditions (updated_at DESC);

-- [maintenance_records]
-- 도로 구간에 대해 수행되는 유지보수 작업의 전체 생애주기를 관리하는 테이블.
-- inspection_event_id로 어떤 탐측 이벤트가 이 조치를 트리거했는지 역추적할 수 있다.
-- (단, 정기 점검 등 이벤트 없이 생성되는 조치도 있으므로 nullable로 설계한다)
-- priority는 트리거 이벤트의 grade에서 자동 결정되며(GRADE_1→URGENT 등),
-- status의 전이(PENDING→SCHEDULED→IN_PROGRESS→COMPLETED)를 통해
-- 담당자 배정부터 완료까지 진행 상황을 추적한다.
-- started_at, completed_at을 별도 관리하여 작업 소요 시간 분석에도 활용할 수 있다.
CREATE TABLE maintenance_records (
    id                  UUID                 PRIMARY KEY DEFAULT gen_random_uuid(),
    road_segment_id     UUID                 NOT NULL REFERENCES road_segments(id),
    inspection_event_id UUID                 REFERENCES inspection_events(id),  -- 트리거 이벤트
    maintenance_type    maintenance_type     NOT NULL,
    status              maintenance_status   NOT NULL DEFAULT 'PENDING',
    priority            maintenance_priority NOT NULL,
    scheduled_at        TIMESTAMPTZ,
    started_at          TIMESTAMPTZ,
    completed_at        TIMESTAMPTZ,
    cost_krw            BIGINT,
    contractor          VARCHAR(255),
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at          TIMESTAMPTZ
);

CREATE INDEX idx_maintenance_records_segment    ON maintenance_records (road_segment_id);
CREATE INDEX idx_maintenance_records_status     ON maintenance_records (status);
CREATE INDEX idx_maintenance_records_priority   ON maintenance_records (priority);
CREATE INDEX idx_maintenance_records_created_at ON maintenance_records (created_at DESC);
CREATE INDEX idx_maintenance_records_updated_at ON maintenance_records (updated_at DESC);

-- [alerts]
-- PCI 스코어 기반으로 생성되는 담당자 알림을 관리하는 테이블.
-- alert_type은 pci_score에서 결정된다.
--   pciScore < 25  → URGENT         (긴급 조치)
--   pciScore < 50  → NEED_JUDGEMENT (추가 판단 요청)
--   pciScore < 70  → MONITORING     (모니터링)
-- maintenance_record_id: 알림과 연계된 정비 기록.
--   도로 구간이 매핑된 경우에만 maintenance_records가 생성되므로 nullable로 설계한다.
--   (예: 도로 구간 외 지역 탐측, pci_score가 양호한 경우 등)
-- status(PENDING→SENT→ACKNOWLEDGED→RESOLVED) 흐름으로
-- 알림 발송 실패 재시도, 미확인 알림 현황 파악 등에 활용한다.
CREATE TABLE alerts (
    id                    UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    inspection_event_id   UUID         NOT NULL REFERENCES inspection_events(id),
    maintenance_record_id UUID         REFERENCES maintenance_records(id),  -- 연계 정비 기록 (없을 수 있음)
    alert_type            alert_type   NOT NULL,
    status                alert_status NOT NULL DEFAULT 'PENDING',
    sent_at               TIMESTAMPTZ,
    acknowledged_at       TIMESTAMPTZ,
    created_at            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ  NOT NULL DEFAULT now(),
    deleted_at            TIMESTAMPTZ
);

CREATE INDEX idx_alerts_event_id          ON alerts (inspection_event_id);
CREATE INDEX idx_alerts_maintenance_record ON alerts (maintenance_record_id);
CREATE INDEX idx_alerts_status            ON alerts (status);
CREATE INDEX idx_alerts_created_at        ON alerts (created_at DESC);
CREATE INDEX idx_alerts_updated_at        ON alerts (updated_at DESC);
