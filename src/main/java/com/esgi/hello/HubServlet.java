package com.esgi.hello;

import com.esgi.quiz.dao.QuizDAO;
import com.esgi.quiz.model.Quiz;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/hub")
public class HubServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        QuizDAO dao = new QuizDAO();

        // On récupère la liste la plus récente de la BDD
        List<Quiz> freshCatalog = dao.getCatalog();

        // On l'envoie à la JSP via la requête (pas la session, c'est plus léger)
        req.setAttribute("catalog", freshCatalog);

        // On affiche enfin la page
        req.getRequestDispatcher("hub.jsp").forward(req, resp);
    }
}