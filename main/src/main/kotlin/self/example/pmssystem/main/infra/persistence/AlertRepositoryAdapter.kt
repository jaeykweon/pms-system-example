package self.example.pmssystem.main.infra.persistence

import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.service.AlertRepository
import java.util.UUID

@Component
class AlertRepositoryAdapter(
    private val jpaRepository: AlertJpaRepository,
) : AlertRepository {

    override fun save(alert: Alert): Alert =
        jpaRepository.save(alert)

    override fun findById(id: UUID): Alert? =
        jpaRepository.findById(id).orElse(null)
}
