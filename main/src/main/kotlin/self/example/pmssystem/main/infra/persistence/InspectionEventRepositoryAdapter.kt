package self.example.pmssystem.main.infra.persistence

import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.InspectionEvent
import self.example.pmssystem.main.service.InspectionEventRepository

@Component
class InspectionEventRepositoryAdapter(
    private val jpaRepository: InspectionEventJpaRepository,
) : InspectionEventRepository {

    override fun save(event: InspectionEvent): InspectionEvent =
        jpaRepository.save(event)
}
