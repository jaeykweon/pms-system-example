package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.MaintenanceRecord

interface MaintenanceRecordRepository {

    fun save(record: MaintenanceRecord): MaintenanceRecord
}
