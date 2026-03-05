package self.example.pmssystem.main.infra.persistence

import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.InboxEvent
import self.example.pmssystem.main.service.InboxEventRepository
import java.util.UUID

@Component
class InboxEventRepositoryAdapter(
    private val jpaRepository: InboxEventJpaRepository,
) : InboxEventRepository {

    override fun existsByIdempotencyKey(idempotencyKey: UUID): Boolean =
        jpaRepository.existsByIdempotencyKey(idempotencyKey)

    override fun save(inboxEvent: InboxEvent): InboxEvent =
        jpaRepository.save(inboxEvent)

    override fun findById(id: UUID): InboxEvent? =
        jpaRepository.findById(id).orElse(null)
}
