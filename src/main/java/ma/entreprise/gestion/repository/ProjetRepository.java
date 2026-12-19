package ma.entreprise.gestion.repository;

import ma.entreprise.gestion.entity.Projet;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProjetRepository extends JpaRepository<Projet, Long> {
}
