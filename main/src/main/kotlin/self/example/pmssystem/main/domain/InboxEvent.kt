package self.example.pmssystem.main.domain

import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import self.example.pmssystem.main.domain.type.InboxStatus
import java.time.OffsetDateTime
import java.util.UUID

@DynamicUpdate
@Entity
@Table(name = "inbox_events")
class InboxEvent(
    val idempotencyKey: UUID,
    val topic: String,
    val partition: Short,
    val kafkaOffset: Long,

    @Column(columnDefinition = "jsonb")
    val payload: String,

) : JpaBaseEntity() {

    @Enumerated(EnumType.STRING)
    var status: InboxStatus = InboxStatus.PENDING
        protected set

    var retryCount: Short = 0
        protected set

    var errorMessage: String? = null
        protected set

    var processedAt: OffsetDateTime? = null
        protected set

    fun startProcessing() {
        status = InboxStatus.PROCESSING
        updatedAt = OffsetDateTime.now()
    }

    fun markAsProcessed() {
        status = InboxStatus.PROCESSED
        processedAt = OffsetDateTime.now()
        updatedAt = OffsetDateTime.now()
    }

    fun markAsFailed(message: String) {
        status = InboxStatus.FAILED
        errorMessage = message
        retryCount = (retryCount + 1).toShort()
        updatedAt = OffsetDateTime.now()
    }
}

