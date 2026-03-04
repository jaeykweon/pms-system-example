package self.example.pmssystem.main.domain

import com.github.f4b6a3.uuid.UuidCreator
import jakarta.persistence.Id
import jakarta.persistence.MappedSuperclass
import java.time.OffsetDateTime
import java.util.UUID

/**
 * LocalDateTime 대신 OffsetDateTime을 사용한다.
 * 이 시스템은 엣지 디바이스가 다양한 지역에 배포될 수 있고,
 * detected_at처럼 디바이스 현지 시각을 그대로 기록해야 하는 필드가 존재한다.
 * OffsetDateTime은 UTC 오프셋 정보를 포함하므로 시간대가 다른 환경 간에도
 * 시각을 명확하게 비교·변환할 수 있다.
 * DB 컬럼 타입인 TIMESTAMPTZ(timestamp with time zone)와도 자연스럽게 대응된다.
 */
@MappedSuperclass
abstract class JpaBaseEntity(

    // UUID v7을 사용한다.
    // v4(랜덤)는 삽입 시 B-tree 인덱스의 임의 위치에 페이지를 추가해 페이지 분할과 캐시 미스를 유발한다.
    // v7은 타임스탬프가 상위 비트에 포함되어 단조 증가하므로 항상 인덱스 끝에 삽입된다.
    @Id
    val id: UUID = UuidCreator.getTimeOrderedEpoch(),

    val createdAt: OffsetDateTime = OffsetDateTime.now(),
) {
    var updatedAt: OffsetDateTime = OffsetDateTime.now()
        protected set

    var deletedAt: OffsetDateTime? = null
        protected set
}
