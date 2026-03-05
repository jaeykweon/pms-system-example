package self.example.pmssystem.main.infra.kafka.dto

import self.example.pmssystem.main.domain.type.DefectType
import java.math.BigDecimal
import java.time.OffsetDateTime
import java.util.UUID

data class InspectionEventMessage(
    val idempotencyKey: UUID,
    val deviceCode: String,
    val defectType: DefectType?,
    val confidenceScore: BigDecimal,
    val pciScore: BigDecimal?,
    val latitude: BigDecimal,
    val longitude: BigDecimal,
    val sensorData: Map<String, Any>,
    val detectedAt: OffsetDateTime,
)
