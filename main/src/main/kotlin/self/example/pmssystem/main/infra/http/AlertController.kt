package self.example.pmssystem.main.infra.http

import org.springframework.data.domain.Page
import org.springframework.data.domain.Pageable
import org.springframework.data.domain.Sort
import org.springframework.data.web.PageableDefault
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType
import self.example.pmssystem.main.service.AlertQueryRepository
import self.example.pmssystem.main.service.AlertUseCase
import java.util.UUID

@RestController
@RequestMapping("/api/v1/alerts")
class AlertController(
    private val alertQueryRepository: AlertQueryRepository,
    private val alertUseCase: AlertUseCase,
) {

    @GetMapping
    fun getAlerts(
        @RequestParam(required = false) status: AlertStatus?,
        @RequestParam(required = false) alertType: AlertType?,
        @PageableDefault(size = 20, sort = ["createdAt"], direction = Sort.Direction.DESC) pageable: Pageable,
    ): Page<AlertResponse> =
        alertQueryRepository.findAll(status, alertType, pageable)
            .map { AlertResponse.from(it) }

    @GetMapping("/{id}")
    fun getAlert(@PathVariable id: UUID): ResponseEntity<AlertResponse> {
        val alert = alertQueryRepository.findById(id) ?: return ResponseEntity.notFound().build()
        return ResponseEntity.ok(AlertResponse.from(alert))
    }

    @PatchMapping("/{id}/acknowledge")
    fun acknowledge(@PathVariable id: UUID): ResponseEntity<Void> {
        alertUseCase.acknowledge(id)
        return ResponseEntity.noContent().build()
    }

    @PatchMapping("/{id}/resolve")
    fun resolve(@PathVariable id: UUID): ResponseEntity<Void> {
        alertUseCase.resolve(id)
        return ResponseEntity.noContent().build()
    }
}
