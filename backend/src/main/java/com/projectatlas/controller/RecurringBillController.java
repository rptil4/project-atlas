package com.projectatlas.controller;

import com.projectatlas.entity.RecurringBill;
import com.projectatlas.repository.RecurringBillRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/recurring-bills")
@CrossOrigin(origins = "*")
public class RecurringBillController {

    private final RecurringBillRepository repository;

    public RecurringBillController(
            RecurringBillRepository repository) {
        this.repository = repository;
    }

    @PostMapping
    public RecurringBill create(
            @RequestBody RecurringBill bill) {
        return repository.save(bill);
    }

    @GetMapping
    public List<RecurringBill> getAll() {
        return repository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @GetMapping("/active")
    public List<RecurringBill> getActive() {
        return repository.findByActiveTrueAndOwnerEmail(CurrentAccount.email());
    }

    @PutMapping("/{id}")
    public RecurringBill update(
            @PathVariable Long id,
            @RequestBody RecurringBill bill) {

        return repository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .map(existing -> {
                    existing.setName(bill.getName());
                    existing.setAmount(bill.getAmount());
                    existing.setCategory(bill.getCategory());
                    existing.setDueDay(bill.getDueDay());
                    existing.setFrequency(bill.getFrequency());
                    existing.setActive(bill.isActive());

                    return repository.save(existing);
                })
                .orElseThrow(() ->
                        new RuntimeException(
                                "Recurring bill not found: " + id));
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        repository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(repository::delete);
    }
}