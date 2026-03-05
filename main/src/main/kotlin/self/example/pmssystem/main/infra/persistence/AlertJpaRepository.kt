package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.repository.JpaRepository
import self.example.pmssystem.main.domain.Alert
import java.util.UUID

interface AlertJpaRepository : JpaRepository<Alert, UUID>
