package br.com.livraria.controle;

import br.com.livraria.dao.PedidoDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/admin/pedidos/alterar_status")
public class AdminPedidoServlet extends HttpServlet {

    private PedidoDAO pedidoDAO = new PedidoDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int pedidoId = Integer.parseInt(req.getParameter("pedidoId"));
            String novoStatus = req.getParameter("novoStatus");

            if (novoStatus != null && !novoStatus.trim().isEmpty()) {
                pedidoDAO.atualizarStatus(pedidoId, novoStatus.trim());
                br.com.livraria.util.LogTransacaoUtil.registrar("ADMINISTRADOR", "UPDATE", "Pedido", "Pedido #" + pedidoId + " alterado para status " + novoStatus.trim());
            }

            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_OK);
                resp.setContentType("application/json");
                resp.getWriter().write("{\"success\": true}");
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.getWriter().write("{\"error\": \"" + e.getMessage() + "\"}");
                return;
            }
        }
        resp.sendRedirect(req.getContextPath() + "/admin/pedidos");
    }
}
