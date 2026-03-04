package self.example.pmssystem.main.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.FetchType
import jakarta.persistence.ManyToOne
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import org.locationtech.jts.geom.Point
import self.example.pmssystem.main.domain.type.DefectType
import self.example.pmssystem.main.domain.type.EventStatus
import self.example.pmssystem.main.domain.type.InspectionGrade
import java.math.BigDecimal
import java.time.OffsetDateTime

@DynamicUpdate
@Entity
@Table(name = "inspection_events")
class InspectionEvent(

    @ManyToOne(fetch = FetchType.LAZY)
    val inboxEvent: InboxEvent,

    @ManyToOne(fetch = FetchType.LAZY)
    val device: EdgeDevice,

    @Enumerated(EnumType.STRING)
    val grade: InspectionGrade? = null,

    @Enumerated(EnumType.STRING)
    val defectType: DefectType? = null,

    val confidenceScore: BigDecimal,

    /**
     * Spring Framework의 Point 클래스가 아님
     */
    val location: Point,

    @Column(columnDefinition = "jsonb")
    val sensorData: String,

    val detectedAt: OffsetDateTime,
    val receivedAt: OffsetDateTime = OffsetDateTime.now(),

    ) : JpaBaseEntity() {

    @ManyToOne(fetch = FetchType.LAZY)
    var roadSegment: RoadSegment? = null
        protected set

    var imageUrl: String? = null
        protected set

    @Enumerated(EnumType.STRING)
    var status: EventStatus = EventStatus.RECEIVED
        protected set
}

