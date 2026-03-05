package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.repository.JpaRepository
import self.example.pmssystem.main.domain.InspectionEvent
import java.util.UUID

interface InspectionEventJpaRepository : JpaRepository<InspectionEvent, UUID>
