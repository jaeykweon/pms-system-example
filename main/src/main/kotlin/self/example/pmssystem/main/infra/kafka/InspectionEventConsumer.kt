package self.example.pmssystem.main.infra.kafka

import com.fasterxml.jackson.databind.ObjectMapper
import org.apache.kafka.clients.consumer.ConsumerRecord
import org.slf4j.LoggerFactory
import org.springframework.context.ApplicationEventPublisher
import org.springframework.kafka.annotation.KafkaListener
import org.springframework.kafka.support.Acknowledgment
import org.springframework.stereotype.Component
import self.example.pmssystem.main.infra.kafka.dto.InspectionEventMessage
import self.example.pmssystem.main.service.InboxEventUseCase
import self.example.pmssystem.main.service.NewInspectionEvent

@Component
class InspectionEventConsumer(
    private val inboxEventUseCase: InboxEventUseCase,
    private val eventPublisher: ApplicationEventPublisher,
    private val objectMapper: ObjectMapper,
) {

    private val log = LoggerFactory.getLogger(javaClass)

    @KafkaListener(
        topics = ["\${kafka.topics.inspection-events}"],
        groupId = "\${kafka.consumer.group-id}",
        containerFactory = "kafkaListenerContainerFactory",
    )
    fun consume(record: ConsumerRecord<String, String>, ack: Acknowledgment) {
        log.debug(
            "Kafka message received: topic={}, partition={}, offset={}",
            record.topic(), record.partition(), record.offset(),
        )

        try {
            val message = objectMapper.readValue(record.value(), InspectionEventMessage::class.java)

            val inboxEventId = inboxEventUseCase.receiveMessage(
                InboxEventUseCase.ReceiveMessageCommand(
                    idempotencyKey = message.idempotencyKey,
                    topic = record.topic(),
                    partition = record.partition().toShort(),
                    kafkaOffset = record.offset(),
                    payload = record.value(),
                )
            )

            if (inboxEventId != null) {
                eventPublisher.publishEvent(NewInspectionEvent(inboxEventId))
            }

            ack.acknowledge()
        } catch (e: Exception) {
            log.error(
                "Failed to process Kafka message: topic={}, partition={}, offset={}",
                record.topic(), record.partition(), record.offset(), e,
            )
            throw e
        }
    }
}
