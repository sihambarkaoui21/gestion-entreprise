package ma.entreprise.gestion.service;

import java.util.List;
import java.util.Optional;
import ma.entreprise.gestion.entity.Employe;
import ma.entreprise.gestion.repository.EmployeRepository;
import org.springframework.stereotype.Service;

@Service
public class EmployeService {

    private final EmployeRepository repository;

    public EmployeService(EmployeRepository repository) {
        this.repository = repository;
    }

    public List<Employe> listerTous() {
        return repository.findAll();
    }

    public Optional<Employe> chercherParId(Long id) {
        return repository.findById(id);
    }

    public Employe enregistrer(Employe employe) {
        return repository.save(employe);
    }

    public boolean supprimer(Long id) {
        if (!repository.existsById(id)) {
            return false;
        }
        repository.deleteById(id);
        return true;
    }
}
