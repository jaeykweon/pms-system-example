package self.example.pmssystem.main.service

import self.example.pmssystem.main.domain.PavementCondition

interface PavementConditionRepository {

    fun save(condition: PavementCondition): PavementCondition
}
