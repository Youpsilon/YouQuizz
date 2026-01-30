package com.esgi.hello;

import com.esgi.quiz.dao.QuizDAO;
import com.esgi.quiz.model.Question;
import com.esgi.quiz.model.Quiz;
import com.esgi.quiz.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/quiz")
public class QuizServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idParam = req.getParameter("id");
        if (idParam != null) {
            int quizId = Integer.parseInt(idParam);
            QuizDAO dao = new QuizDAO();
            Quiz quiz = dao.getQuizById(quizId);

            if (quiz != null) {
                HttpSession session = req.getSession();
                session.setAttribute("currentQuiz", quiz);
                session.setAttribute("currentQuestionIndex", 0);
                session.setAttribute("score", 0);
                session.setAttribute("quizId", quizId);
                req.getRequestDispatcher("quiz.jsp").forward(req, resp);
            } else {
                resp.sendRedirect("hub.jsp");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        Quiz quiz = (Quiz) session.getAttribute("currentQuiz");
        Integer currentIndex = (Integer) session.getAttribute("currentQuestionIndex");
        Integer currentScore = (Integer) session.getAttribute("score");

        if (quiz == null || currentIndex == null) {
            resp.sendRedirect("hub.jsp");
            return;
        }

        // Récupération de la réponse envoyée par le JavaScript
        int answer = Integer.parseInt(req.getParameter("answer"));
        List<Question> questions = quiz.getQuestions();

        // Vérification du score
        if (answer == questions.get(currentIndex).getCorrectAnswerIndex()) {
            currentScore++;
            session.setAttribute("score", currentScore);
        }

        currentIndex++;
        if (currentIndex < questions.size()) {
            session.setAttribute("currentQuestionIndex", currentIndex);
            resp.sendRedirect("quiz.jsp");
        } else {
            // --- FIN DU QUIZ ---
            User user = (User) session.getAttribute("user");
            QuizDAO dao = new QuizDAO();

            // 1. Calcul du nouveau score total
            // On ajoute le score de la session actuelle au score total déjà possédé par l'user
            int newTotalScore = user.getTotalScore() + currentScore;
            user.setTotalScore(newTotalScore);

            // 2. Mise à jour du score en BDD
            // On passe l'objet user qui contient maintenant le score cumulé à jour
            dao.saveUserScore(user);

            // 3. Mise à jour de l'utilisateur en SESSION pour la Navbar
            // On recharge l'utilisateur depuis la BDD pour être sûr d'avoir les données synchronisées
            User updatedUser = dao.getUserByUsername(user.getUsername());
            session.setAttribute("user", updatedUser);

            // 4. Envoyer le leaderboard et afficher les résultats
            req.setAttribute("leaderboard", dao.getLeaderboard());
            req.getRequestDispatcher("result.jsp").forward(req, resp);
        }
    }
}