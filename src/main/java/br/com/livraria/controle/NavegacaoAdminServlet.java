package br.com.livraria.controle;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {
    "/admin/index",
    "/admin/pedidos",
    "/admin/trocas"
})
public class NavegacaoAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        
        if ("/admin/pedidos".equals(path)) {
            br.com.livraria.dao.PedidoDAO pDao = new br.com.livraria.dao.PedidoDAO();
            try {
                java.util.List<br.com.livraria.dominio.EntidadeDominio> pedidos = pDao.consultar(new br.com.livraria.dominio.Pedido());
                req.setAttribute("pedidos", pedidos);
            } catch(Exception e) {
                e.printStackTrace();
            }
        }
        
        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
