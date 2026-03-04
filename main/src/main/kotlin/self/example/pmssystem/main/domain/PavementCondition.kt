package self.example.pmssystem.main.domain

import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.FetchType
import jakarta.persistence.ManyToOne
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import self.example.pmssystem.main.domain.type.AssessmentMethod
import self.example.pmssystem.main.domain.type.ConditionGrade
import java.math.BigDecimal
import java.time.OffsetDateTime

@DynamicUpdate
@Entity
@Table(name = "pavement_conditions")
class PavementCondition(
    @ManyToOne(fetch = FetchType.LAZY)
    val roadSegment: RoadSegment,

    val pciScore: BigDecimal,

    @Enumerated(EnumType.STRING)
    val conditionGrade: ConditionGrade,

    @Enumerated(EnumType.STRING)
    val assessmentMethod: AssessmentMethod = AssessmentMethod.AI_AUTOMATED,

    val assessedAt: OffsetDateTime = OffsetDateTime.now(),

) : JpaBaseEntity() {

    var notes: String? = null
        protected set
}

