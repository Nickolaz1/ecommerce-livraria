package br.com.livraria.controle;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {
    "/cliente/carrinho",
    "/cliente/cadastro",
    "/cliente/catalogo",
    "/cliente/chatbot",
    "/cliente/checkout",
    "/cliente/conta",
    "/cliente/cupons",
    "/cliente/pedidos",
    "/cliente/trocas"
})
public class NavegacaoClienteServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/cliente/cadastro".equals(path)) {
            br.com.livraria.dao.ClienteDAO dao = new br.com.livraria.dao.ClienteDAO();
            req.setAttribute("bandeiras", dao.consultarBandeiras());
        }
        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
