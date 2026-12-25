package com.projectatlas.controller;

import com.projectatlas.entity.Income;
import com.projectatlas.repository.IncomeRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/v1/incomes")
@CrossOrigin(origins = "*")
public class IncomeController {

    private final IncomeRepository incomeRepository;

    public IncomeController(IncomeRepository incomeRepository) {
        this.incomeRepository = incomeRepository;
    }

    @PostMapping
    public Income createIncome(@RequestBody CreateIncomeRequest request) {
        if (request.amount() <= 0 || !Double.isFinite(request.amount())) {
            throw new IllegalArgumentException("Income amount must be greater than zero");
        }
        Income income = new Income();
        income.setAmount(request.amount());
        income.setSource(request.source());
        income.setNote(request.note());
        income.setCreatedAt(request.createdAt());
        return incomeRepository.save(income);
    }

    public record CreateIncomeRequest(double amount, String source, String note, LocalDateTime createdAt) {}

    @GetMapping
    public List<Income> getIncomes() {
        return incomeRepository.findAllByOwnerEmail(CurrentAccount.email());
    }
    @DeleteMapping("/{id}")
public void deleteIncome(@PathVariable Long id) {
    incomeRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(incomeRepository::delete);
}
}