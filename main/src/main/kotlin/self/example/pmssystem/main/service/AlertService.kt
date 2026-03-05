package self.example.pmssystem.main.service

import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.domain.InspectionEvent
import self.example.pmssystem.main.domain.MaintenanceRecord
import self.example.pmssystem.main.domain.type.AlertType
import java.math.BigDecimal
import java.util.UUID

private val PCI_URGENT = BigDecimal("25")
private val PCI_NEED_JUDGEMENT = BigDecimal("50")
private val PCI_MONITORING = BigDecimal("70")

@Service
class AlertService(
    private val alertRepository: AlertRepository,
) : AlertUseCase {

    private val logger = LoggerFactory.getLogger(javaClass)

    @Transactional
    fun evaluateAndCreate(inspectionEvent: InspectionEvent, maintenanceRecord: MaintenanceRecord?) {
        val alertType = determineAlertType(inspectionEvent.pciScore) ?: return

        val alert = alertRepository.save(Alert(inspectionEvent, alertType, maintenanceRecord))

        logger.debug(
            "Alert created: alertId={}, inspectionEventId={}, alertType={}, maintenanceRecordId={}, pciScore={}",
            alert.id, inspectionEvent.id, alertType, maintenanceRecord?.id, inspectionEvent.pciScore,
        )
    }

    @Transactional
    override fun acknowledge(alertId: UUID) {
        val alert = alertRepository.findById(alertId)
            ?: throw NoSuchElementException("Alert not found: $alertId")
        alert.acknowledge()
    }

    @Transactional
    override fun resolve(alertId: UUID) {
        val alert = alertRepository.findById(alertId)
            ?: throw NoSuchElementException("Alert not found: $alertId")
        alert.resolve()
    }

    private fun determineAlertType(pciScore: BigDecimal?): AlertType? = when {
        pciScore == null                    -> null
        pciScore < PCI_URGENT              -> AlertType.URGENT
        pciScore < PCI_NEED_JUDGEMENT      -> AlertType.NEED_JUDGEMENT
        pciScore < PCI_MONITORING          -> AlertType.MONITORING
        else                               -> null
    }
}
