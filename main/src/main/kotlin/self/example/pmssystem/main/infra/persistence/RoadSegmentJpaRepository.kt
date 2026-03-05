package self.example.pmssystem.main.infra.persistence

import org.locationtech.jts.geom.Point
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.Query
import self.example.pmssystem.main.domain.RoadSegment
import java.util.UUID

interface RoadSegmentJpaRepository : JpaRepository<RoadSegment, UUID> {

    @Query(
        value = """
            SELECT * FROM road_segments
            WHERE ST_DWithin(geom::geography, ST_SetSRID(:point, 4326)::geography, :distanceMeters)
            ORDER BY geom::geography <-> ST_SetSRID(:point, 4326)::geography
            LIMIT 1
        """,
        nativeQuery = true,
    )
    fun findNearestWithin(point: Point, distanceMeters: Double): RoadSegment?
}
