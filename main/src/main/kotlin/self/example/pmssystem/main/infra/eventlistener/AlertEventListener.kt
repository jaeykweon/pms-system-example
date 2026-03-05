package self.example.pmssystem.main.infra.eventlistener

import org.springframework.stereotype.Component
import org.springframework.transaction.event.TransactionPhase
import org.springframework.transaction.event.TransactionalEventListener
import self.example.pmssystem.main.service.AlertService
import self.example.pmssystem.main.service.InspectionEventSaved
import self.example.pmssystem.main.service.MaintenanceRecordService
import self.example.pmssystem.main.service.PavementConditionService

@Component
class AlertEventListener(
    private val pavementConditionService: PavementConditionService,
    private val maintenanceRecordService: MaintenanceRecordService,
    private val alertService: AlertService,
) {

    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    fun onInspectionEventSaved(event: InspectionEventSaved) {
        val inspectionEvent = event.inspectionEvent
        pavementConditionService.createFromInspection(inspectionEvent)
        val maintenanceRecord = maintenanceRecordService.createFromInspection(inspectionEvent)
        alertService.evaluateAndCreate(inspectionEvent, maintenanceRecord)
    }
}
