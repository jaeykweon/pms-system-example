package self.example.pmssystem.main.service

import org.springframework.data.domain.Page
import org.springframework.data.domain.Pageable
import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType
import java.util.UUID

interface AlertQueryRepository {
    fun findAll(status: AlertStatus?, alertType: AlertType?, pageable: Pageable): Page<Alert>
    fun findById(id: UUID): Alert?
}
