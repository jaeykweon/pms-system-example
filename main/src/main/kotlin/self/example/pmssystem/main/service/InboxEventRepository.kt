package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.InboxEvent
import java.util.UUID

interface InboxEventRepository {

    fun existsByIdempotencyKey(idempotencyKey: UUID): Boolean

    fun save(inboxEvent: InboxEvent): InboxEvent

    fun findById(id: UUID): InboxEvent?
}
