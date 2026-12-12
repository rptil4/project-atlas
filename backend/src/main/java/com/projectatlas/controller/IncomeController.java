package com.projectatlas.controller;

import com.projectatlas.entity.Income;
import com.projectatlas.repository.IncomeRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/incomes")
@CrossOrigin(origins = "*")
public class IncomeController {

    private final IncomeRepository incomeRepository;

    public IncomeController(IncomeRepository incomeRepository) {
        this.incomeRepository = incomeRepository;
    }

    @PostMapping
    public Income createIncome(@RequestBody Income income) {
        return incomeRepository.save(income);
    }

    @GetMapping
    public List<Income> getIncomes() {
        return incomeRepository.findAllByOwnerEmail(CurrentAccount.email());
    }
    @DeleteMapping("/{id}")
public void deleteIncome(@PathVariable Long id) {
    incomeRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(incomeRepository::delete);
}
}