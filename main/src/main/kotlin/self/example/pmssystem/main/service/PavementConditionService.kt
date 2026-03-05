package self.example.pmssystem.main.service

import org.slf4j.LoggerFactory
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import self.example.pmssystem.main.domain.InspectionEvent
import self.example.pmssystem.main.domain.PavementCondition
import self.example.pmssystem.main.domain.type.ConditionGrade
import java.math.BigDecimal

private val PCI_EXCELLENT = BigDecimal("85")
private val PCI_GOOD      = BigDecimal("70")
private val PCI_FAIR      = BigDecimal("55")
private val PCI_POOR      = BigDecimal("40")

@Service
class PavementConditionService(
    private val pavementConditionRepository: PavementConditionRepository,
) {

    private val logger = LoggerFactory.getLogger(javaClass)

    @Transactional
    fun createFromInspection(inspectionEvent: InspectionEvent) {
        val roadSegment = inspectionEvent.roadSegment ?: run {
            logger.debug("Skipping PavementCondition: no roadSegment on inspectionEvent={}", inspectionEvent.id)
            return
        }
        val pciScore = inspectionEvent.pciScore ?: run {
            logger.debug("Skipping PavementCondition: no pciScore on inspectionEvent={}", inspectionEvent.id)
            return
        }

        val condition = pavementConditionRepository.save(
            PavementCondition(
                roadSegment = roadSegment,
                pciScore = pciScore,
                conditionGrade = determineConditionGrade(pciScore),
            )
        )

        logger.debug(
            "PavementCondition created: id={}, segment={}, grade={}, pciScore={}",
            condition.id, roadSegment.segmentCode, condition.conditionGrade, pciScore,
        )
    }

    private fun determineConditionGrade(pciScore: BigDecimal): ConditionGrade = when {
        pciScore >= PCI_EXCELLENT -> ConditionGrade.EXCELLENT
        pciScore >= PCI_GOOD      -> ConditionGrade.GOOD
        pciScore >= PCI_FAIR      -> ConditionGrade.FAIR
        pciScore >= PCI_POOR      -> ConditionGrade.POOR
        else                      -> ConditionGrade.VERY_POOR
    }
}
