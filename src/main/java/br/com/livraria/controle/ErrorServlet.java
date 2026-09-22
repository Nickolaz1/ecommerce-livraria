package br.com.livraria.controle;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/errorHandler")
public class ErrorServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handleError(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handleError(req, resp);
    }

    private void handleError(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String requestUri = (String) req.getAttribute("javax.servlet.error.request_uri");
        
        if (requestUri != null) {
            if (requestUri.startsWith(req.getContextPath() + "/admin")) {
                resp.sendRedirect(req.getContextPath() + "/admin/index");
                return;
            } else if (requestUri.startsWith(req.getContextPath() + "/cliente")) {
                resp.sendRedirect(req.getContextPath() + "/cliente/cadastro");
                return;
            }
        }
        
        resp.sendRedirect(req.getContextPath() + "/cliente/cadastro");
    }
}
