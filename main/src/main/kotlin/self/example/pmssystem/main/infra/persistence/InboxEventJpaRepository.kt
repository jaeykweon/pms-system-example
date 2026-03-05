package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.repository.JpaRepository
import self.example.pmssystem.main.domain.InboxEvent
import java.util.UUID

interface InboxEventJpaRepository : JpaRepository<InboxEvent, UUID> {

    fun existsByIdempotencyKey(idempotencyKey: UUID): Boolean
}
