package self.example.pmssystem.main.infra.eventlistener

import org.springframework.scheduling.annotation.Async
import org.springframework.stereotype.Component
import org.springframework.context.event.EventListener
import self.example.pmssystem.main.service.InspectionEventProcessorService
import self.example.pmssystem.main.service.NewInspectionEvent

@Component
class InboxEventListener(
    private val processorService: InspectionEventProcessorService,
) {

    @Async
    @EventListener
    fun onNewInspectionEvent(event: NewInspectionEvent) {
        processorService.processOne(event.inboxEventId)
    }
}
