package com.projectatlas.controller;

import com.projectatlas.entity.Person;
import com.projectatlas.repository.PersonRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Locale;

@RestController
@RequestMapping("/api/v1/people")
@CrossOrigin(origins = "*")
public class PersonController {

    private final PersonRepository personRepository;

    public PersonController(PersonRepository personRepository) {
        this.personRepository = personRepository;
    }

    @GetMapping
    public List<Person> getPeople() {
        return personRepository.findAllByOwnerEmail(CurrentAccount.email());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Person createPerson(@RequestBody Person person) {
        String ownerEmail = CurrentAccount.email();
        validate(person);
        person.setName(person.getName().trim());
        person.setPhone(normalizePhone(person.getPhone()));
        person.setEmail(normalizeEmail(person.getEmail()));
        person.setNotes(normalizeOptionalText(person.getNotes()));
        // Set ownership explicitly rather than relying on a persistence callback.
        person.setOwnerEmail(ownerEmail);
        return personRepository.save(person);
    }

    @PutMapping("/{id}")
    public Person updatePerson(@PathVariable Long id, @RequestBody Person request) {
        String ownerEmail = CurrentAccount.email();
        validate(request);

        Person person = personRepository.findByIdAndOwnerEmail(id, ownerEmail)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Person not found"));

        person.setName(request.getName().trim());
        person.setPhone(normalizePhone(request.getPhone()));
        person.setEmail(normalizeEmail(request.getEmail()));
        person.setNotes(normalizeOptionalText(request.getNotes()));
        return personRepository.save(person);
    }

    @DeleteMapping("/{id}")
    public void deletePerson(@PathVariable Long id) {
        personRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(personRepository::delete);
    }

    private void validate(Person person) {
        if (person.getName() == null || person.getName().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Person name is required");
        }
        if (person.getName().trim().length() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Name must be 100 characters or fewer");
        }
        String phone = normalizePhone(person.getPhone());
        if (phone != null && !phone.matches("(?:\\+?91)?[6-9]\\d{9}")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Enter a valid Indian mobile number with 10 digits");
        }
        String email = normalizeEmail(person.getEmail());
        if (email != null && !email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Enter a valid email address");
        }
    }

    private String normalizePhone(String phone) {
        if (phone == null || phone.isBlank()) return null;
        String trimmed = phone.trim();
        String digits = trimmed.replaceAll("\\D", "");
        return trimmed.startsWith("+") ? "+" + digits : digits;
    }

    private String normalizeEmail(String email) {
        return email == null || email.isBlank() ? null : email.trim().toLowerCase(Locale.ROOT);
    }

    private String normalizeOptionalText(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
