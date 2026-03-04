package self.example.pmssystem.main.domain

import jakarta.persistence.Entity
import jakarta.persistence.EnumType
import jakarta.persistence.Enumerated
import jakarta.persistence.Table
import org.hibernate.annotations.DynamicUpdate
import org.locationtech.jts.geom.LineString
import self.example.pmssystem.main.domain.type.RoadType
import java.math.BigDecimal

@DynamicUpdate
@Entity
@Table(name = "road_segments")
class RoadSegment(

    val segmentCode: String,
    val name: String,

    @Enumerated(EnumType.STRING)
    val roadType: RoadType,

    val geom: LineString,

    val lengthMeters: BigDecimal? = null,

    ) : JpaBaseEntity()

