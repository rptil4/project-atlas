package com.projectatlas.controller;

import com.projectatlas.entity.Debt;
import com.projectatlas.entity.Person;
import com.projectatlas.repository.DebtRepository;
import com.projectatlas.repository.PersonRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/v1/debts")
@CrossOrigin(origins = "*")
public class DebtController {

    private final DebtRepository debtRepository;
    private final PersonRepository personRepository;

    public DebtController(
            DebtRepository debtRepository,
            PersonRepository personRepository) {
        this.debtRepository = debtRepository;
        this.personRepository = personRepository;
    }

    @GetMapping
    public List<Debt> getDebts() {
        return debtRepository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @GetMapping("/open")
    public List<Debt> getOpenDebts() {
        return debtRepository.findBySettledFalseAndOwnerEmailOrderByDateDesc(CurrentAccount.email());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Debt createDebt(@RequestBody DebtRequest request) {

        Person person = personRepository.findByIdAndOwnerEmail(request.personId(), CurrentAccount.email())
                .orElseThrow(() -> new RuntimeException("Person not found"));

        Debt debt = new Debt();
        debt.setPerson(person);
        debt.setAmount(request.amount());
        debt.setDirection(Debt.Direction.valueOf(request.direction()));
        debt.setDate(request.date());
        debt.setNote(request.note());
        debt.setSettled(false);

        return debtRepository.save(debt);
    }

    @PutMapping("/{id}/settle")
    public Debt settleDebt(@PathVariable Long id) {

        Debt debt = debtRepository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .orElseThrow(() -> new RuntimeException("Debt not found"));

        debt.setSettled(true);

        return debtRepository.save(debt);
    }

    @DeleteMapping("/{id}")
    public void deleteDebt(@PathVariable Long id) {
        debtRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(debtRepository::delete);
    }

    public record DebtRequest(
            Long personId,
            Double amount,
            String direction,
            LocalDate date,
            String note
    ) {
    }
}
