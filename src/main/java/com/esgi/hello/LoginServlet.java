package com.esgi.hello;

import com.esgi.quiz.model.User;
import com.esgi.quiz.dao.QuizDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String passwordParam = req.getParameter("password");

        // LOG : Vérification des paramètres reçus de la JSP
        System.out.println("[Servlet] Paramètres reçus -> Pseudo: " + username + " | Password: " + passwordParam);

        QuizDAO dao = new QuizDAO();
        User user = dao.checkLogin(username, passwordParam);

        if (user != null) {
            System.out.println("[Servlet] Login réussi, redirection vers hub.jsp");
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            getServletContext().setAttribute("catalog", dao.getCatalog());
            resp.sendRedirect("hub");
        } else {
            System.out.println("[Servlet] Login échoué, redirection vers index.jsp avec erreur");
            resp.sendRedirect("index.jsp?error=1");
        }
    }
}