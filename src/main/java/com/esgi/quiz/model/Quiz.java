package com.esgi.quiz.model;

import java.io.Serializable;
import java.util.List;

public class Quiz implements Serializable {
    private int id;
    private String title;
    private String theme;
    private List<Question> questions;

    public Quiz(int id, String title, String theme, List<Question> questions) {
        this.id = id;
        this.title = title;
        this.theme = theme;
        this.questions = questions;
    }


    // Getters
    public int getId() { return id; }
    public String getTitle() { return title; }
    public String getTheme() { return theme; }
    public List<Question> getQuestions() { return questions; }
}