package self.example.pmssystem.main.service

import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import self.example.pmssystem.main.domain.InspectionEvent
import self.example.pmssystem.main.domain.MaintenanceRecord
import self.example.pmssystem.main.domain.MaintenancePriority
import self.example.pmssystem.main.domain.MaintenanceType
import java.math.BigDecimal

private val PCI_URGENT    = BigDecimal("25")
private val PCI_HIGH      = BigDecimal("40")
private val PCI_MEDIUM    = BigDecimal("55")
private val PCI_THRESHOLD = BigDecimal("70") // 이 미만일 때만 정비 기록 생성

@Service
class MaintenanceRecordService(
    private val maintenanceRecordRepository: MaintenanceRecordRepository,
) {

    private val logger = LoggerFactory.getLogger(javaClass)

    @Transactional
    fun createFromInspection(inspectionEvent: InspectionEvent): MaintenanceRecord? {
        val roadSegment = inspectionEvent.roadSegment ?: run {
            logger.debug("Skipping MaintenanceRecord: no roadSegment on inspectionEvent={}", inspectionEvent.id)
            return null
        }
        val pciScore = inspectionEvent.pciScore ?: run {
            logger.debug("Skipping MaintenanceRecord: no pciScore on inspectionEvent={}", inspectionEvent.id)
            return null
        }
        if (pciScore >= PCI_THRESHOLD) return null

        val record = maintenanceRecordRepository.save(
            MaintenanceRecord(
                roadSegment = roadSegment,
                inspectionEvent = inspectionEvent,
                maintenanceType = determineMaintenanceType(pciScore),
                priority = determinePriority(pciScore),
            )
        )

        logger.debug(
            "MaintenanceRecord created: id={}, segment={}, type={}, priority={}, pciScore={}",
            record.id, roadSegment.segmentCode, record.maintenanceType, record.priority, pciScore,
        )
        return record
    }

    private fun determineMaintenanceType(pciScore: BigDecimal): MaintenanceType = when {
        pciScore < PCI_URGENT -> MaintenanceType.RECONSTRUCTION
        pciScore < PCI_HIGH   -> MaintenanceType.RESURFACING
        pciScore < PCI_MEDIUM -> MaintenanceType.PATCHING
        else                  -> MaintenanceType.CRACK_SEALING
    }

    private fun determinePriority(pciScore: BigDecimal): MaintenancePriority = when {
        pciScore < PCI_URGENT -> MaintenancePriority.URGENT
        pciScore < PCI_HIGH   -> MaintenancePriority.HIGH
        pciScore < PCI_MEDIUM -> MaintenancePriority.MEDIUM
        else                  -> MaintenancePriority.LOW
    }
}
