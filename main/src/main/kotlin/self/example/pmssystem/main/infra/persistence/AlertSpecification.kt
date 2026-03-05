package self.example.pmssystem.main.infra.persistence

import org.springframework.data.jpa.domain.Specification
import self.example.pmssystem.main.domain.Alert
import self.example.pmssystem.main.domain.type.AlertStatus
import self.example.pmssystem.main.domain.type.AlertType

object AlertSpecification {

    fun notDeleted(): Specification<Alert> =
        Specification { root, _, cb -> cb.isNull(root.get<Any>("deletedAt")) }

    fun statusEq(status: AlertStatus?): Specification<Alert> =
        Specification { root, _, cb ->
            status?.let { cb.equal(root.get<AlertStatus>("status"), it) }
        }

    fun alertTypeEq(alertType: AlertType?): Specification<Alert> =
        Specification { root, _, cb ->
            alertType?.let { cb.equal(root.get<AlertType>("alertType"), it) }
        }
}
