package self.example.pmssystem.main.infra.persistence

import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.PavementCondition
import self.example.pmssystem.main.service.PavementConditionRepository

@Component
class PavementConditionRepositoryAdapter(
    private val jpaRepository: PavementConditionJpaRepository,
) : PavementConditionRepository {

    override fun save(condition: PavementCondition): PavementCondition =
        jpaRepository.save(condition)
}
