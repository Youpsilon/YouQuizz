package com.esgi.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebFilter(urlPatterns = {"/hub.jsp", "/quiz.jsp", "/result.jsp", "/quiz"})
public class AuthFilter implements Filter {
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        HttpSession session = request.getSession(false);

        // Vérifie si l'utilisateur est en session
        if (session != null && session.getAttribute("user") != null) {
            chain.doFilter(req, resp); // C'est bon, on passe
        } else {
            // Pas d'utilisateur -> retour au login
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }
}