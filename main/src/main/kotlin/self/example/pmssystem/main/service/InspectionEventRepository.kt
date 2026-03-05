package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.InspectionEvent

interface InspectionEventRepository {

    fun save(event: InspectionEvent): InspectionEvent
}
