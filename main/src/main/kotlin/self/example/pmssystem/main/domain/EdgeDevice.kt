package self.example.pmssystem.main.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import self.example.pmssystem.main.domain.type.DeviceStatus
import java.time.OffsetDateTime

@DynamicUpdate
@Entity
@Table(name = "edge_devices")
class EdgeDevice(
    val deviceCode: String,
    val registeredAt: OffsetDateTime = OffsetDateTime.now(),
) : JpaBaseEntity() {

    @Enumerated(EnumType.STRING)
    var status: DeviceStatus = DeviceStatus.ACTIVE
        protected set

    var lastSeenAt: OffsetDateTime? = null
        protected set

    @Column(columnDefinition = "jsonb")
    var metadata: String? = null
        protected set
}

