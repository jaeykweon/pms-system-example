package self.example.pmssystem.main.service

import java.util.UUID

interface InboxEventUseCase {

    fun receiveMessage(command: ReceiveMessageCommand): UUID?

    data class ReceiveMessageCommand(
        val idempotencyKey: UUID,
        val topic: String,
        val partition: Short,
        val kafkaOffset: Long,
        val payload: String,
    )
}
