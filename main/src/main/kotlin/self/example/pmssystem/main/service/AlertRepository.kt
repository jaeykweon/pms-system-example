package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.Alert
import java.util.UUID

interface AlertRepository {
    fun save(alert: Alert): Alert
    fun findById(id: UUID): Alert?
}
