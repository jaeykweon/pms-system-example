package self.example.pmssystem.main.infra.persistence

import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.MaintenanceRecord
import self.example.pmssystem.main.service.MaintenanceRecordRepository

@Component
class MaintenanceRecordRepositoryAdapter(
    private val jpaRepository: MaintenanceRecordJpaRepository,
) : MaintenanceRecordRepository {

    override fun save(record: MaintenanceRecord): MaintenanceRecord =
        jpaRepository.save(record)
}
