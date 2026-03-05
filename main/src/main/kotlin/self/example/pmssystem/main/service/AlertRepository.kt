package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.Alert

interface AlertRepository {

    fun save(alert: Alert): Alert
}
