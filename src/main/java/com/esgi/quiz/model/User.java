package com.esgi.quiz.model;

import java.io.Serializable;

public class User implements Serializable {
    private String username;
    private int totalScore;
    private String role; // "ADMIN" ou "PLAYER"

    public User() {}

    // Constructeur complet indispensable pour le DAO
    public User(String username, String role) {
        this.username = username;
        this.role = role;
        this.totalScore = 0;
    }

    // Getters et Setters
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public int getTotalScore() { return totalScore; }
    public void setTotalScore(int totalScore) { this.totalScore = totalScore; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
}