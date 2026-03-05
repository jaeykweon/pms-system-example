package self.example.pmssystem.main.infra.persistence

import org.locationtech.jts.geom.Point
import org.springframework.stereotype.Component
import self.example.pmssystem.main.domain.RoadSegment
import self.example.pmssystem.main.service.RoadSegmentRepository

@Component
class RoadSegmentRepositoryAdapter(
    private val jpaRepository: RoadSegmentJpaRepository,
) : RoadSegmentRepository {

    override fun findNearestWithin(point: Point, distanceMeters: Double): RoadSegment? =
        jpaRepository.findNearestWithin(point, distanceMeters)
}
