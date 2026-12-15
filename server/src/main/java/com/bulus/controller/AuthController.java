package com.bulus.controller;

import com.bulus.dto.*;
import com.bulus.model.User;
import com.bulus.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthController(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequest req) {
        if (isBlank(req.getFullName()) || isBlank(req.getUsername())
                || isBlank(req.getEmail()) || isBlank(req.getPassword())) {
            return error(HttpStatus.BAD_REQUEST, "Tüm alanlar zorunlu");
        }
        if (req.getPassword().length() < 6) {
            return error(HttpStatus.BAD_REQUEST, "Şifre en az 6 karakter olmalı");
        }
        String email = req.getEmail().trim().toLowerCase();
        if (userRepository.existsByEmail(email)) {
            return error(HttpStatus.CONFLICT, "Bu e-posta zaten kayıtlı");
        }
        if (userRepository.existsByUsername(req.getUsername().trim())) {
            return error(HttpStatus.CONFLICT, "Bu kullanıcı adı alınmış");
        }

        User user = new User();
        user.setFullName(req.getFullName().trim());
        user.setUsername(req.getUsername().trim());
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(req.getPassword()));
        user = userRepository.save(user);

        return ResponseEntity.status(HttpStatus.CREATED).body(toResponse(user));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest req) {
        if (isBlank(req.getEmail()) || isBlank(req.getPassword())) {
            return error(HttpStatus.BAD_REQUEST, "E-posta ve şifre gerekli");
        }
        return userRepository.findByEmail(req.getEmail().trim().toLowerCase())
                .filter(u -> passwordEncoder.matches(req.getPassword(), u.getPassword()))
                .<ResponseEntity<?>>map(u -> ResponseEntity.ok(toResponse(u)))
                .orElseGet(() -> error(HttpStatus.UNAUTHORIZED, "E-posta veya şifre hatalı"));
    }

    private UserResponse toResponse(User u) {
        return new UserResponse(u.getId(), u.getFullName(), u.getUsername(), u.getEmail());
    }

    private ResponseEntity<?> error(HttpStatus status, String message) {
        return ResponseEntity.status(status).body(Map.of("message", message));
    }

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}