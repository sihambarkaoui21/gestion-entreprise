package ma.entreprise.gestion.service;

import java.util.List;
import java.util.Optional;
import ma.entreprise.gestion.entity.Projet;
import ma.entreprise.gestion.repository.ProjetRepository;
import org.springframework.stereotype.Service;

@Service
public class ProjetService {

    private final ProjetRepository repository;

    public ProjetService(ProjetRepository repository) {
        this.repository = repository;
    }

    public List<Projet> listerTous() {
        return repository.findAll();
    }

    public Optional<Projet> chercherParId(Long id) {
        return repository.findById(id);
    }

    public Projet enregistrer(Projet projet) {
        return repository.save(projet);
    }

    public boolean supprimer(Long id) {
        if (!repository.existsById(id)) {
            return false;
        }
        repository.deleteById(id);
        return true;
    }
}
