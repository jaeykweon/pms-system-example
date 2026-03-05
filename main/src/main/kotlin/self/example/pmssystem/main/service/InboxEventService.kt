package self.example.pmssystem.main.service

import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import self.example.pmssystem.main.domain.InboxEvent
import java.util.UUID

@Service
class InboxEventService(
    private val inboxEventRepository: InboxEventRepository,
) : InboxEventUseCase {

    private val log = LoggerFactory.getLogger(javaClass)

    @Transactional
    override fun receiveMessage(command: InboxEventUseCase.ReceiveMessageCommand): UUID? {
        if (inboxEventRepository.existsByIdempotencyKey(command.idempotencyKey)) {
            log.info(
                "Duplicate message skipped: idempotencyKey={}, topic={}, offset={}",
                command.idempotencyKey, command.topic, command.kafkaOffset,
            )
            return null
        }

        val inboxEvent = InboxEvent(
            idempotencyKey = command.idempotencyKey,
            topic = command.topic,
            partition = command.partition,
            kafkaOffset = command.kafkaOffset,
            payload = command.payload,
        )

        inboxEventRepository.save(inboxEvent)

        log.debug(
            "InboxEvent saved: id={}, topic={}, offset={}",
            inboxEvent.id, command.topic, command.kafkaOffset,
        )

        return inboxEvent.id
    }
}
