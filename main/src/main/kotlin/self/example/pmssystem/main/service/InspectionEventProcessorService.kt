package self.example.pmssystem.main.service

import com.fasterxml.jackson.databind.ObjectMapper
import org.locationtech.jts.geom.Coordinate
import org.locationtech.jts.geom.GeometryFactory
import org.locationtech.jts.geom.PrecisionModel
import org.slf4j.LoggerFactory
import org.springframework.context.ApplicationEventPublisher
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Propagation
import org.springframework.transaction.annotation.Transactional
import self.example.pmssystem.main.domain.InspectionEvent
import self.example.pmssystem.main.infra.kafka.dto.InspectionEventMessage
import java.util.UUID

private const val ROAD_SEGMENT_SEARCH_RADIUS_METERS = 50.0

@Service
class InspectionEventProcessorService(
    private val inboxEventRepository: InboxEventRepository,
    private val edgeDeviceRepository: EdgeDeviceRepository,
    private val inspectionEventRepository: InspectionEventRepository,
    private val roadSegmentRepository: RoadSegmentRepository,
    private val objectMapper: ObjectMapper,
    private val eventPublisher: ApplicationEventPublisher,
) {

    private val logger = LoggerFactory.getLogger(javaClass)
    private val geometryFactory = GeometryFactory(PrecisionModel(), 4326)

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    fun processOne(eventId: UUID) {
        val inboxEvent = inboxEventRepository.findById(eventId) ?: run {
            logger.warn("InboxEvent not found: id={}", eventId)
            return
        }

        inboxEvent.startProcessing()

        try {
            val message = objectMapper.readValue(inboxEvent.payload, InspectionEventMessage::class.java)

            val device = edgeDeviceRepository.findByDeviceCode(message.deviceCode)
                ?: throw IllegalStateException("EdgeDevice not found: deviceCode=${message.deviceCode}")

            val location = geometryFactory.createPoint(
                Coordinate(message.longitude.toDouble(), message.latitude.toDouble())
            )

            val inspectionEvent = InspectionEvent(
                inboxEvent = inboxEvent,
                device = device,
                defectType = message.defectType,
                confidenceScore = message.confidenceScore,
                pciScore = message.pciScore,
                location = location,
                sensorData = objectMapper.writeValueAsString(message.sensorData),
                detectedAt = message.detectedAt,
            )

            val roadSegment = roadSegmentRepository.findNearestWithin(location, ROAD_SEGMENT_SEARCH_RADIUS_METERS)
            if (roadSegment != null) {
                inspectionEvent.assignRoadSegment(roadSegment)
            } else {
                logger.warn(
                    "No road segment found within {}m: lat={}, lon={}",
                    ROAD_SEGMENT_SEARCH_RADIUS_METERS, message.latitude, message.longitude,
                )
            }

            inspectionEventRepository.save(inspectionEvent)
            inboxEvent.markAsProcessed()
            eventPublisher.publishEvent(InspectionEventSaved(inspectionEvent))

            logger.debug(
                "InboxEvent processed: id={}, device={}, segment={}, detectedAt={}",
                eventId, message.deviceCode, roadSegment?.segmentCode, message.detectedAt,
            )
        } catch (e: Exception) {
            inboxEvent.markAsFailed(e.message ?: "Unknown error")
            logger.error("Failed to process InboxEvent: id={}", eventId, e)
        }
    }
}
