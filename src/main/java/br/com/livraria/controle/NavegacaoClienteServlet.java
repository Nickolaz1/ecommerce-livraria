package br.com.livraria.controle;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(urlPatterns = {
    "/cliente/cadastro",
    "/cliente/chatbot",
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
        } else if ("/cliente/cupons".equals(path)) {
            br.com.livraria.dao.ClienteDAO dao = new br.com.livraria.dao.ClienteDAO();
            br.com.livraria.dominio.Cliente filtroCli = new br.com.livraria.dominio.Cliente(); filtroCli.setRanking(null); java.util.List<br.com.livraria.dominio.EntidadeDominio> clientes = dao.consultar(filtroCli);
            if (!clientes.isEmpty()) {
                br.com.livraria.dao.CupomDAO cupomDAO = new br.com.livraria.dao.CupomDAO();
                br.com.livraria.dominio.Cupom filtro = new br.com.livraria.dominio.Cupom();
                try {
                    java.util.List cupons = cupomDAO.consultar(filtro); System.out.println("Cupons encontrados: " + cupons.size()); req.setAttribute("cupons", cupons);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        } else if ("/cliente/pedidos".equals(path)) {
            br.com.livraria.dao.ClienteDAO dao = new br.com.livraria.dao.ClienteDAO();
            br.com.livraria.dominio.Cliente filtroCli = new br.com.livraria.dominio.Cliente(); filtroCli.setRanking(null); java.util.List<br.com.livraria.dominio.EntidadeDominio> clientes = dao.consultar(filtroCli);
            if (!clientes.isEmpty()) {
                int lastId = clientes.get(clientes.size() - 1).getId(); System.out.println("Cliente ID: " + lastId);
                br.com.livraria.dao.PedidoDAO pDao = new br.com.livraria.dao.PedidoDAO();
                br.com.livraria.dominio.Pedido filtroP = new br.com.livraria.dominio.Pedido();
                filtroP.setClienteId(lastId);
                try {
                    java.util.List peds = pDao.consultar(filtroP); System.out.println("Pedidos encontrados: " + peds.size()); req.setAttribute("pedidos", peds);
                } catch(Exception e) {
                    e.printStackTrace();
                }
            }
        } else if ("/cliente/conta".equals(path)) {
            br.com.livraria.dao.ClienteDAO dao = new br.com.livraria.dao.ClienteDAO();
            br.com.livraria.dominio.Cliente filtroCli = new br.com.livraria.dominio.Cliente(); filtroCli.setRanking(null); java.util.List<br.com.livraria.dominio.EntidadeDominio> clientes = dao.consultar(filtroCli);
            if (!clientes.isEmpty()) {
                // Pega o id do primeiro cliente (ou do recém cadastrado)
                int lastId = clientes.get(clientes.size() - 1).getId(); System.out.println("Cliente ID: " + lastId);
                br.com.livraria.dominio.Cliente logado = dao.consultarPorId(lastId);
                req.setAttribute("cliente", logado);
                req.setAttribute("bandeiras", dao.consultarBandeiras());
            }
        }
        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}

