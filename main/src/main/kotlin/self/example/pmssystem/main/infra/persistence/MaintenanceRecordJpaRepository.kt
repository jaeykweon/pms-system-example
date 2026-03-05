package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.repository.JpaRepository
import self.example.pmssystem.main.domain.MaintenanceRecord
import java.util.UUID

interface MaintenanceRecordJpaRepository : JpaRepository<MaintenanceRecord, UUID>
