package com.esgi.hello;

import com.esgi.quiz.dao.QuizDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String user = req.getParameter("reg_username");
        String pass = req.getParameter("reg_password");

        QuizDAO dao = new QuizDAO();
        boolean created = dao.createUser(user, pass);

        if (created) {
            // Succès : on retourne à l'index avec le message de succès
            resp.sendRedirect("index.jsp?success=1");
        } else {
            // Échec : on retourne à l'index avec l'erreur register
            resp.sendRedirect("index.jsp?error=register");
        }
    }
}