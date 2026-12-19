package ma.entreprise.gestion.repository;

import ma.entreprise.gestion.entity.Employe;
import org.springframework.data.jpa.repository.JpaRepository;

public interface EmployeRepository extends JpaRepository<Employe, Long> {
}
