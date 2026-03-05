package self.example.pmssystem.main.service

import java.util.UUID

interface AlertUseCase {
    fun acknowledge(alertId: UUID)
    fun resolve(alertId: UUID)
}
