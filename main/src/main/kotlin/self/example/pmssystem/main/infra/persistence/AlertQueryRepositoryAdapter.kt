package self.example.pmssystem.main.infra.persistence

import org.springframework.data.domain.Page
import org.springframework.data.domain.Pageable
import org.springframework.data.jpa.domain.Specification
import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType
import self.example.pmssystem.main.service.AlertQueryRepository
import java.util.UUID

@Component
class AlertQueryRepositoryAdapter(
    private val jpaRepository: AlertJpaRepository,
) : AlertQueryRepository {

    override fun findAll(status: AlertStatus?, alertType: AlertType?, pageable: Pageable): Page<Alert> {
        val spec = Specification.allOf(
            AlertSpecification.notDeleted(),
            AlertSpecification.statusEq(status),
            AlertSpecification.alertTypeEq(alertType),
        )
        return jpaRepository.findAll(spec, pageable)
    }

    override fun findById(id: UUID): Alert? =
        jpaRepository.findWithDetailsById(id).orElse(null)
}
