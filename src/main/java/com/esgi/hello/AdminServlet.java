package com.esgi.hello;

import com.esgi.quiz.dao.QuizDAO;
import com.esgi.quiz.model.Question;
import com.esgi.quiz.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    private QuizDAO dao = new QuizDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // Sécurité : On bloque l'accès si pas Admin
        if (user == null || !"ADMIN".equals(user.getRole())) {
            resp.sendRedirect("hub");
            return;
        }

        // On charge la liste des users pour la colonne de gauche
        req.setAttribute("users", dao.getAllUsers());
        req.getRequestDispatcher("admin.jsp").forward(req, resp);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession session = req.getSession();

        // Dans le doPost de AdminServlet.java
        if ("deleteQuiz".equals(action)) {
            int quizId = Integer.parseInt(req.getParameter("quizId"));
            dao.deleteQuiz(quizId);

            // On redirige vers hub pour voir le catalogue mis à jour
            resp.sendRedirect("hub");
            return;
        }

        if ("createQuiz".equals(action)) {
            try {
                String title = req.getParameter("title");
                int catId = Integer.parseInt(req.getParameter("categoryId"));
                String[] qIndices = req.getParameterValues("questionIds");

                if (qIndices == null || qIndices.length == 0) {
                    throw new Exception("Le quiz doit contenir au moins une question.");
                }

                List<Question> questions = new ArrayList<>();
                for (String i : qIndices) {
                    String statement = req.getParameter("q_statement_" + i);
                    String image = req.getParameter("q_image_" + i);
                    int correct = Integer.parseInt(req.getParameter("q_correct_" + i));

                    List<String> options = new ArrayList<>();
                    options.add(req.getParameter("q_opt1_" + i));
                    options.add(req.getParameter("q_opt2_" + i));
                    options.add(req.getParameter("q_opt3_" + i));

                    questions.add(new Question(statement, options, correct, (image.isEmpty() ? null : image)));
                }

                dao.createFullQuiz(title, catId, questions);

                // Message de succès
                session.setAttribute("message", "Succès ! Le quiz '" + title + "' a été publié.");
                session.setAttribute("messageType", "success");

            } catch (Exception e) {
                e.printStackTrace();
                // Message d'erreur
                session.setAttribute("message", "Erreur lors de la création : " + e.getMessage());
                session.setAttribute("messageType", "error");
            }
        }
        resp.sendRedirect("admin");
    }
}