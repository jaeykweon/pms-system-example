package self.example.pmssystem.main.infra.http

import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.domain.MaintenanceRecord
import self.example.pmssystem.main.domain.RoadSegment
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType
import self.example.pmssystem.main.domain.type.DefectType
import self.example.pmssystem.main.domain.type.RoadType
import self.example.pmssystem.main.domain.MaintenancePriority
import self.example.pmssystem.main.domain.MaintenanceStatus
import self.example.pmssystem.main.domain.MaintenanceType
import java.math.BigDecimal
import java.time.OffsetDateTime
import java.util.UUID

data class AlertResponse(
    val id: UUID,
    val alertType: AlertType,
    val status: AlertStatus,
    val pciScore: BigDecimal?,
    val defectType: DefectType?,
    val detectedAt: OffsetDateTime,
    val createdAt: OffsetDateTime,
    val roadSegment: RoadSegmentSummary?,
    val maintenance: MaintenanceSummary?,
) {
    data class RoadSegmentSummary(
        val segmentCode: String,
        val name: String,
        val roadType: RoadType,
    )

    data class MaintenanceSummary(
        val id: UUID,
        val maintenanceType: MaintenanceType,
        val priority: MaintenancePriority,
        val status: MaintenanceStatus,
    )

    companion object {
        fun from(alert: Alert): AlertResponse {
            // maintenanceRecord의 roadSegment 우선, 없으면 inspectionEvent의 roadSegment
            val roadSegment: RoadSegment? =
                alert.maintenanceRecord?.roadSegment ?: alert.inspectionEvent.roadSegment

            return AlertResponse(
                id = alert.id,
                alertType = alert.alertType,
                status = alert.status,
                pciScore = alert.inspectionEvent.pciScore,
                defectType = alert.inspectionEvent.defectType,
                detectedAt = alert.inspectionEvent.detectedAt,
                createdAt = alert.createdAt,
                roadSegment = roadSegment?.let {
                    RoadSegmentSummary(
                        segmentCode = it.segmentCode,
                        name = it.name,
                        roadType = it.roadType,
                    )
                },
                maintenance = alert.maintenanceRecord?.let {
                    MaintenanceSummary(
                        id = it.id,
                        maintenanceType = it.maintenanceType,
                        priority = it.priority,
                        status = it.status,
                    )
                },
            )
        }
    }
}
