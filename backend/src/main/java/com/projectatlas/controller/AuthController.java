package com.projectatlas.controller;

import com.projectatlas.entity.AtlasUser;
import com.projectatlas.repository.AtlasUserRepository;
import com.projectatlas.security.JwtService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.util.Locale;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {
    private final AtlasUserRepository users;
    private final PasswordEncoder passwords;
    private final JwtService tokens;

    public AuthController(AtlasUserRepository users, PasswordEncoder passwords, JwtService tokens) {
        this.users = users; this.passwords = passwords; this.tokens = tokens;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        if (!request.password().matches("^(?=.*[A-Za-z])(?=.*[0-9])(?=.*[^A-Za-z0-9]).{12,72}$")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Password must be 12–72 characters and include a letter, a number and a special character");
        }
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        if (users.existsByEmailIgnoreCase(email)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "An account with this email already exists");
        }
        AtlasUser user = users.save(new AtlasUser(email, request.displayName().trim(),
                passwords.encode(request.password())));
        return new AuthResponse(tokens.issue(user.getEmail()), "Bearer", user.getEmail(), user.getDisplayName());
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        String email = request.email().trim().toLowerCase(Locale.ROOT);
        AtlasUser user = users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password"));
        if (!user.isEnabled() || !passwords.matches(request.password(), user.getPasswordHash())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password");
        }
        return new AuthResponse(tokens.issue(user.getEmail()), "Bearer", user.getEmail(), user.getDisplayName());
    }

    public record RegisterRequest(@NotBlank @Email @Size(max=254) String email,
                                  @NotBlank @Size(min=2,max=100) String displayName,
                                  @NotBlank @Size(min=12,max=72) String password) {}
    public record LoginRequest(@NotBlank @Email @Size(max=254) String email,
                               @NotBlank @Size(min=1,max=72) String password) {}
    public record AuthResponse(String accessToken, String tokenType, String email, String displayName) {}
}