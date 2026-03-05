package self.example.pmssystem.main.domain

import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.FetchType
import jakarta.persistence.ManyToOne
import jakarta.persistence.OneToOne
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType
import self.example.pmssystem.main.domain.MaintenanceRecord
import java.time.OffsetDateTime

@DynamicUpdate
@Entity
@Table(name = "alerts")
class Alert(

    @ManyToOne(fetch = FetchType.LAZY)
    val inspectionEvent: InspectionEvent,

    @Enumerated(EnumType.STRING)
    val alertType: AlertType,

    @ManyToOne(fetch = FetchType.LAZY)
    val maintenanceRecord: MaintenanceRecord? = null,

    ) : JpaBaseEntity() {

    @Enumerated(EnumType.STRING)
    var status: AlertStatus = AlertStatus.PENDING
        protected set

    var sentAt: OffsetDateTime? = null
        protected set

    var acknowledgedAt: OffsetDateTime? = null
        protected set

    fun acknowledge() {
        check(status == AlertStatus.SENT) { "Cannot acknowledge alert in status: $status" }
        status = AlertStatus.ACKNOWLEDGED
        acknowledgedAt = OffsetDateTime.now()
    }

    fun resolve() {
        check(status == AlertStatus.ACKNOWLEDGED) { "Cannot resolve alert in status: $status" }
        status = AlertStatus.RESOLVED
    }
}

