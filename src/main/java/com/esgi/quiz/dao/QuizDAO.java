package com.esgi.quiz.dao;

import com.esgi.quiz.model.Question;
import com.esgi.quiz.model.Quiz;
import com.esgi.quiz.model.User;
import java.sql.*;
import java.util.*;

public class QuizDAO {
    // Configuration de la connexion
    private final String url = "jdbc:mysql://localhost:3306/quiz_db?useSSL=false&serverTimezone=UTC";
    private final String user = "root";
    private final String password = "root"; // Assure-toi que c'est bien ton mdp MySQL


    public QuizDAO() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[DAO] Driver MySQL non trouvé !");
        }
    }

    public boolean createUser(String username, String passwordParam) {
        String sql = "INSERT INTO users (username, password, role, total_score) VALUES (?, ?, 'PLAYER', 0)";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            st.setString(2, passwordParam);
            st.executeUpdate();
            return true;
        } catch (SQLException e) {
            System.err.println("[DAO] Erreur Inscription : " + e.getMessage());
            return false;
        }
    }

    public User checkLogin(String username, String passwordParam) {
        String sql = "SELECT * FROM users WHERE username = ? AND password = ?";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            st.setString(2, passwordParam);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    User u = new User(rs.getString("username"), rs.getString("role"));
                    u.setTotalScore(rs.getInt("total_score"));
                    return u;
                }
            }
        } catch (SQLException e) {
            System.err.println("[DAO] Erreur Login : " + e.getMessage());
        }
        return null;
    }

    public void deleteQuiz(int quizId) {
        String deleteQuestions = "DELETE FROM questions WHERE quiz_id = ?";
        String deleteQuiz = "DELETE FROM quizzes WHERE id = ?";

        try (Connection conn = DriverManager.getConnection(url, user, password)) {
            conn.setAutoCommit(false); // Utilisation d'une transaction
            try (PreparedStatement st1 = conn.prepareStatement(deleteQuestions);
                 PreparedStatement st2 = conn.prepareStatement(deleteQuiz)) {

                // 1. Supprimer les questions
                st1.setInt(1, quizId);
                st1.executeUpdate();

                // 2. Supprimer le quiz
                st2.setInt(1, quizId);
                st2.executeUpdate();

                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Quiz> getCatalog() {
        List<Quiz> catalog = new ArrayList<>();
        String sql = "SELECT q.id, q.title, c.name as theme FROM quizzes q JOIN categories c ON q.category_id = c.id";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                int id = rs.getInt("id");
                // CHARGEMENT RÉEL DES QUESTIONS ICI
                List<Question> questions = getQuestionsByQuizId(id);
                catalog.add(new Quiz(id, rs.getString("title"), rs.getString("theme"), questions));
            }
        } catch (SQLException e) {
            System.err.println("[DAO] Erreur Catalogue : " + e.getMessage());
        }
        return catalog;
    }

    public Quiz getQuizById(int id) {
        String sql = "SELECT q.id, q.title, c.name as theme FROM quizzes q " +
                "JOIN categories c ON q.category_id = c.id WHERE q.id = ?";

        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {

            st.setInt(1, id);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    List<Question> questions = getQuestionsByQuizId(id);

                    // --- ALÉATOIRE ICI ---
                    Collections.shuffle(questions); // Mélange l'ordre des questions
                    for (Question q : questions) {
                        q.shuffleAnswers(); // Mélange l'ordre des réponses pour chaque question
                    }
                    // ----------------------

                    return new Quiz(rs.getInt("id"), rs.getString("title"), rs.getString("theme"), questions);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Récupérer tous les utilisateurs pour la liste de gauche
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT username, role, total_score FROM users ORDER BY total_score DESC";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                User u = new User(rs.getString("username"), rs.getString("role"));
                u.setTotalScore(rs.getInt("total_score"));
                users.add(u);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return users;
    }

    // Supprimer un utilisateur
    public void deleteUser(String username) {
        String sql = "DELETE FROM users WHERE username = ?";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {
            st.setString(1, username);
            st.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    // Créer un quiz complet (Quiz + Questions)
    public void createFullQuiz(String title, int categoryId, List<Question> questions) {
        String quizSql = "INSERT INTO quizzes (title, category_id) VALUES (?, ?)";
        String questSql = "INSERT INTO questions (quiz_id, statement, options, correct_index) VALUES (?, ?, ?, ?)";

        try (Connection conn = DriverManager.getConnection(url, user, password)) {
            conn.setAutoCommit(false); // Transaction pour éviter les quiz vides si erreur

            try (PreparedStatement stQuiz = conn.prepareStatement(quizSql, Statement.RETURN_GENERATED_KEYS)) {
                stQuiz.setString(1, title);
                stQuiz.setInt(2, categoryId);
                stQuiz.executeUpdate();

                ResultSet rs = stQuiz.getGeneratedKeys();
                if (rs.next()) {
                    int quizId = rs.getInt(1);
                    try (PreparedStatement stQuest = conn.prepareStatement(questSql)) {
                        for (Question q : questions) {
                            stQuest.setInt(1, quizId);
                            stQuest.setString(2, q.getStatement());
                            stQuest.setString(3, String.join("|", q.getOptions()));
                            stQuest.setInt(4, q.getCorrectAnswerIndex());
                            stQuest.addBatch();
                        }
                        stQuest.executeBatch();
                    }
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    public User getUserByUsername(String username) {
        String sql = "SELECT * FROM users WHERE username = ?";
        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {

            st.setString(1, username);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    User u = new User(rs.getString("username"), rs.getString("role"));
                    u.setTotalScore(rs.getInt("total_score"));
                    return u;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private List<Question> getQuestionsByQuizId(int quizId) {
        List<Question> questions = new ArrayList<>();
        String sql = "SELECT * FROM questions WHERE quiz_id = ?";

        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {
            st.setInt(1, quizId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    List<String> options = Arrays.asList(rs.getString("options").split("\\|"));
                    // On récupère l'URL de l'image
                    questions.add(new Question(
                            rs.getString("statement"),
                            options,
                            rs.getInt("correct_index"),
                            rs.getString("image_url")
                    ));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return questions;
    }

    /**
     * 3. Sauvegarder ou mettre à jour le score d'un utilisateur
     */
    // Dans src/main/java/com/esgi/quiz/dao/QuizDAO.java

    public void saveUserScore(User userObj) {
        // On met à jour uniquement le score de l'utilisateur existant
        String sql = "UPDATE users SET total_score = total_score + ? WHERE username = ?";

        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql)) {

            st.setInt(1, userObj.getTotalScore()); // On ajoute le score du quiz actuel
            st.setString(2, userObj.getUsername());

            int rowsUpdated = st.executeUpdate();
            if (rowsUpdated > 0) {
                System.out.println("[DAO] Score mis à jour pour " + userObj.getUsername());
            }
        } catch (SQLException e) {
            System.err.println("[DAO] Erreur mise à jour score : " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * 4. Récupérer le classement global (Leaderboard)
     */
    public List<User> getLeaderboard() {
        List<User> leaderboard = new ArrayList<>();
        String sql = "SELECT username, total_score, role FROM users ORDER BY total_score DESC";

        try (Connection conn = DriverManager.getConnection(url, user, password);
             PreparedStatement st = conn.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {

            while (rs.next()) {
                User u = new User(rs.getString("username"), rs.getString("role"));
                u.setTotalScore(rs.getInt("total_score"));
                leaderboard.add(u);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return leaderboard;
    }
}