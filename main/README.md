# PMS Main Server

PMS ( Pavement Management System )의 메인 서버

![알림 화면 예시](알림_화면_예시.png)

(예시 이미지)

- 대시보드: http://localhost:8082/dashboard.html
- 지도: http://localhost:8082/map.html
- 인박스 모니터: http://localhost:8082/inbox-monitor.html
- 탐측 이벤트: http://localhost:8082/inspection-events.html
- PCI 트렌드: http://localhost:8082/pci-trend.html
- 유지보수: http://localhost:8082/maintenance.html
- 알림 센터: http://localhost:8082/alerts.html
- 디바이스: http://localhost:8082/devices.html


## 역할

1. Kafka에서 데이터를 수신하고, DB에 기록
2. 이상 징후 발견 시 담당자 알림 및 처리 차량 호출
   - 즉시 조치 필요, 징후 포착, 추가 판단 필요, 기타
   - 이상이 없다면 기록만
3. 어드민 페이지에서 처리 상황 조회

## 구현

1. 인박스 패턴으로 Kafka에서 데이터 수신 후 이벤트 발행
   - 메시지 중복 처리 방지
   - 메시지 영구 기록
2. 데이터 처리 서비스에서 수신 후 메인 로직 수행
   - 등급에 따라 처리 수행
3. 어드민 페이지에서는 지도를 통해 처리 상황 확인
   - 이상 징후 처리 상황
   - 처리 차량 위치 및 상황

## 테이블 설계

| 테이블                   | 목적           | 역할                                                     |
|-----------------------|--------------|--------------------------------------------------------|
| `inbox_events`        | Kafka 메시지 수신 | 수신한 Kafka 메시지를 즉시 기록. 멱등키로 중복 수신을 방지하고 처리 실패 시 재시도를 지원 |
| `inspection_events`   | 탐측 이벤트       | inbox_events 처리 후 생성되는 도메인 이벤트. 파손 정보와 처리 상태를 관리       |
| `edge_devices`        | 엣지 디바이스 관리   | 차량 탑재 센서 장비를 등록하고 상태를 추적                               |
| `road_segments`       | 도로 구간 관리     | 관리 단위 도로 구간을 PostGIS LineString으로 저장                   |
| `pavement_conditions` | 포장 상태 평가     | 구간별 PCI 점수를 시계열로 누적하여 조치 전후 상태 변화를 추적                  |
| `maintenance_records` | 유지보수 이력      | 탐측 이벤트로부터 시작된 보수 작업의 생애주기(예약→진행→완료)를 관리                |
| `alerts`              | 담당자 알림       | 탐측 등급에 따라 알림을 생성하고 발송·확인 상태를 추적                        |


## 테이블 간 관계

| 테이블 | 참조 대상 | 관계 | 설명 |
|--------|-----------|------|------|
| `inspection_events` | `inbox_events` | N:1 | 하나의 inbox_event로부터 하나의 inspection_event 생성 |
| `inspection_events` | `edge_devices` | N:1 | 어떤 디바이스가 탐측했는지 추적 |
| `inspection_events` | `road_segments` | N:1 (nullable) | 탐측 위치가 속한 도로 구간 (처리 후 매핑) |
| `pavement_conditions` | `road_segments` | N:1 | 구간별 PCI 점수를 시계열로 누적 |
| `maintenance_records` | `road_segments` | N:1 | 보수 작업이 수행되는 도로 구간 |
| `maintenance_records` | `inspection_events` | N:1 (nullable) | 보수 작업을 유발한 탐측 이벤트 (수동 등록 시 null 가능) |
| `alerts` | `inspection_events` | N:1 | 탐측 이벤트에서 발생한 알림 |

```
inbox_events ──────────────── inspection_events ──── alerts
                  1:1(생성)        │          │
                                  │N:1       │N:1
                              edge_devices  road_segments
                                               │1
                                     ┌─────────┤
                                     │N        │N
                          pavement_conditions  maintenance_records
                                               (inspection_events, nullable)
```

## 시각화 HTML 파일

| 파일 | 설명 |
|------|------|
| `dashboard.html` | 전체 현황 대시보드. 주요 지표 카드, 등급별 탐측 분포 차트, 최근 알림 목록 |
| `map.html` | 지도 시각화. 도로 구간을 PCI 등급별 색상으로, 탐측 이벤트를 GRADE별 마커로 표시 |
| `inbox-monitor.html` | 인박스 이벤트 모니터. PENDING/PROCESSING/PROCESSED/FAILED 상태별 현황 및 FAILED 상세 |
| `inspection-events.html` | 탐측 이벤트 목록. 등급/결함 유형/상태 필터, confidence 시각화, 수신 지연 표시 |
| `pci-trend.html` | PCI 시계열 차트. 구간별 PCI 변화 그래프 + 유지보수 완료 시점 마킹 |
| `maintenance.html` | 유지보수 현황. 상태별 칸반 보드, 우선순위별 색상 배지 |
| `alerts.html` | 알림 센터. 미확인 알림 강조, 타입별 탭, 탐측→유지보수 연결 흐름 |
| `devices.html` | 디바이스 현황. 상태별 카드, 마지막 통신 경과 시간으로 장애 감지 |


## 카프카 기본 지식

### 핵심 개념

| 개념                 | 설명                                                          |
|--------------------|-------------------------------------------------------------|
| **Topic**          | 메시지를 분류하는 논리적 채널. 이 프로젝트에서는 엣지 디바이스가 탐측 데이터를 특정 토픽으로 발행     |
| **Partition**      | 토픽을 물리적으로 나눈 단위. 파티션 수만큼 병렬 소비 가능. 같은 파티션 내 메시지는 순서 보장      |
| **Offset**         | 파티션 내 메시지의 순번. 컨슈머는 오프셋을 커밋하여 어디까지 읽었는지 추적                  |
| **Consumer Group** | 같은 그룹 ID를 가진 컨슈머들의 집합. 하나의 파티션은 그룹 내 하나의 컨슈머만 소비 (수평 확장 단위) |
| **Broker**         | 메시지를 저장하고 전달하는 카프카 서버. 여러 브로커가 클러스터를 구성                     |
| **Producer**       | 메시지를 발행하는 주체. 이 프로젝트에서는 엣지 디바이스(센서 장비)                      |
| **Consumer**       | 메시지를 구독하는 주체. 이 프로젝트에서는 Main Server                         |

### 메시지 전달 보장 수준

| 수준 | 설명 | 이 프로젝트 |
|------|------|------------|
| **At-most-once** | 최대 한 번 전달. 유실 가능 | X |
| **At-least-once** | 최소 한 번 전달. 중복 가능 | **사용** (인박스 패턴으로 중복 제거) |
| **Exactly-once** | 정확히 한 번 전달. 카프카 트랜잭션 필요 | 복잡도 대비 인박스 패턴으로 대체 |

### 이 프로젝트에서의 At-least-once + 인박스 패턴

- **컨슈머가 메시지를 수신했지만 오프셋 커밋 전에 장애 발생** → 재시작 시 같은 메시지 재수신
- **`message_id` (멱등키) 로 `inbox_events` 에 UNIQUE 제약** → 중복 삽입 시 무시하여 멱등성 보장
- **DB 저장 성공 후 오프셋 커밋** → 유실 없이 최소 1회 처리 보장

### 컨슈머 설정 주요 옵션

| 설정 | 값 | 이유 |
|------|----|------|
| `enable.auto.commit` | `false` | DB 저장 성공 후 수동 커밋하여 유실 방지 |
| `auto.offset.reset` | `earliest` | 오프셋 정보 없을 때 처음부터 소비 (데이터 유실 방지) |
| `isolation.level` | `read_committed` | 트랜잭션 메시지가 있을 경우 커밋된 것만 읽음 |
| `max.poll.records` | 적절한 배치 크기 | 한 번에 너무 많이 가져오면 처리 시간 초과로 리밸런싱 발생 |

### 파티션 키 전략

엣지 디바이스가 메시지를 발행할 때 **`device_id`를 파티션 키**로 사용하면:
- 동일 디바이스의 메시지가 항상 같은 파티션으로 라우팅
- 파티션 내 순서 보장 → 같은 디바이스의 탐측 데이터 순서 처리 가능

### 리밸런싱 주의사항

컨슈머 그룹에 인스턴스가 추가/제거되면 파티션이 재분배(리밸런싱)된다.
리밸런싱 중에는 소비가 중단되므로, `max.poll.interval.ms` 내에 처리를 완료해야 한다.
인박스 패턴을 사용하면 리밸런싱으로 인한 중복 수신도 멱등키로 안전하게 처리된다.
