package self.example.pmssystem.main.service

import org.locationtech.jts.geom.Point
import self.example.pmssystem.main.domain.RoadSegment

interface RoadSegmentRepository {

    fun findNearestWithin(point: Point, distanceMeters: Double): RoadSegment?
}
