package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.repository.JpaRepository
import self.example.pmssystem.main.domain.PavementCondition
import java.util.UUID

interface PavementConditionJpaRepository : JpaRepository<PavementCondition, UUID>
