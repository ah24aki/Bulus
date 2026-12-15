package com.bulus.dto;

public class UserResponse {

    private Long id;
    private String fullName;
    private String username;
    private String email;

    public UserResponse(Long id, String fullName, String username, String email) {
        this.id = id;
        this.fullName = fullName;
        this.username = username;
        this.email = email;
    }

    public Long getId() { return id; }
    public String getFullName() { return fullName; }
    public String getUsername() { return username; }
    public String getEmail() { return email; }
}