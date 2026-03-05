package self.example.pmssystem.main.infra.persistence

import org.springframework.data.domain.Page
import org.springframework.data.domain.Pageable
import org.springframework.data.jpa.domain.Specification
import org.springframework.data.jpa.repository.EntityGraph
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.JpaSpecificationExecutor
import self.example.pmssystem.main.domain.Alert
import java.util.Optional
import java.util.UUID

interface AlertJpaRepository : JpaRepository<Alert, UUID>, JpaSpecificationExecutor<Alert> {

    @EntityGraph(attributePaths = [
        "inspectionEvent",
        "inspectionEvent.roadSegment",
        "maintenanceRecord",
        "maintenanceRecord.roadSegment",
    ])
    override fun findAll(spec: Specification<Alert>?, pageable: Pageable): Page<Alert>

    @EntityGraph(attributePaths = [
        "inspectionEvent",
        "inspectionEvent.roadSegment",
        "maintenanceRecord",
        "maintenanceRecord.roadSegment",
    ])
    fun findWithDetailsById(id: UUID): Optional<Alert>
}
