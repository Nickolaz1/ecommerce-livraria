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
        } else if ("/cliente/conta".equals(path)) {
            br.com.livraria.dao.ClienteDAO dao = new br.com.livraria.dao.ClienteDAO();
            java.util.List<br.com.livraria.dominio.EntidadeDominio> clientes = dao.consultar(new br.com.livraria.dominio.Cliente());
            if (!clientes.isEmpty()) {
                // Pega o id do primeiro cliente (ou do recém cadastrado)
                int lastId = clientes.get(0).getId();
                br.com.livraria.dominio.Cliente logado = dao.consultarPorId(lastId);
                req.setAttribute("cliente", logado);
                req.setAttribute("bandeiras", dao.consultarBandeiras());
            }
        }
        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
