package com.esgi.quiz.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Question implements Serializable {
    private String statement;
    private List<String> options;
    private int correctAnswerIndex;
    private String imageUrl; // Nouveau champ

    public Question(String statement, List<String> options, int correctAnswerIndex, String imageUrl) {
        this.statement = statement;
        this.options = new ArrayList<>(options);
        this.correctAnswerIndex = correctAnswerIndex;
        this.imageUrl = imageUrl;
    }

    public String getImageUrl() { return imageUrl; }

    // Mélange les réponses et met à jour l'index de la bonne réponse
    public void shuffleAnswers() {
        String correctSaw = options.get(correctAnswerIndex); // Sauvegarde la bonne réponse
        Collections.shuffle(options); // Mélange la liste
        this.correctAnswerIndex = options.indexOf(correctSaw); // Trouve sa nouvelle position
    }

    public String getStatement() { return statement; }
    public List<String> getOptions() { return options; }
    public int getCorrectAnswerIndex() { return correctAnswerIndex; }
}