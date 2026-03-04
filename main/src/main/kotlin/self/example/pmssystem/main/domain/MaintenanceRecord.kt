package self.example.pmssystem.main.domain

import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.FetchType
import jakarta.persistence.ManyToOne
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import java.time.OffsetDateTime

@DynamicUpdate
@Entity
@Table(name = "maintenance_records")
class MaintenanceRecord(

    @ManyToOne(fetch = FetchType.LAZY)
    val roadSegment: RoadSegment,

    @ManyToOne(fetch = FetchType.LAZY)
    val inspectionEvent: InspectionEvent? = null,

    @Enumerated(EnumType.STRING)
    val maintenanceType: MaintenanceType,

    @Enumerated(EnumType.STRING)
    val priority: MaintenancePriority,

) : JpaBaseEntity() {

    @Enumerated(EnumType.STRING)
    var status: MaintenanceStatus = MaintenanceStatus.PENDING
        protected set

    var scheduledAt: OffsetDateTime? = null
        protected set

    var startedAt: OffsetDateTime? = null
        protected set

    var completedAt: OffsetDateTime? = null
        protected set

    var costKrw: Long? = null
        protected set

    var contractor: String? = null
        protected set

    var notes: String? = null
        protected set
}

enum class MaintenanceType {
    PATCHING,
    CRACK_SEALING,
    RESURFACING,
    RECONSTRUCTION,
    OTHER,
}

enum class MaintenanceStatus {
    PENDING,
    SCHEDULED,
    IN_PROGRESS,
    COMPLETED,
    CANCELLED,
    FAILED,
}

enum class MaintenancePriority {
    URGENT,
    HIGH,
    MEDIUM,
    LOW,
}
