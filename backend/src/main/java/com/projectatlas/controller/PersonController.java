package com.projectatlas.controller;

import com.projectatlas.entity.Person;
import com.projectatlas.repository.PersonRepository;
import com.projectatlas.security.CurrentAccount;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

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
        return personRepository.save(person);
    }

    @PutMapping("/{id}")
    public Person updatePerson(
            @PathVariable Long id,
            @RequestBody Person request) {

        Person person = personRepository.findByIdAndOwnerEmail(id, CurrentAccount.email())
                .orElseThrow(() -> new RuntimeException("Person not found"));

        person.setName(request.getName());
        person.setPhone(request.getPhone());
        person.setEmail(request.getEmail());
        person.setNotes(request.getNotes());

        return personRepository.save(person);
    }

    @DeleteMapping("/{id}")
    public void deletePerson(@PathVariable Long id) {
        personRepository.findByIdAndOwnerEmail(id, CurrentAccount.email()).ifPresent(personRepository::delete);
    }
}
