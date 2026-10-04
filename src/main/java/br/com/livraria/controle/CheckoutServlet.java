package br.com.livraria.controle;

import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dominio.Carrinho;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.ItemCarrinho;
import br.com.livraria.dominio.ItemPedido;
import br.com.livraria.dominio.Pedido;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@WebServlet("/cliente/checkout")
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        ClienteDAO dao = new ClienteDAO();
        Cliente filtroCli = new Cliente(); 
        filtroCli.setRanking(null); 
        List<EntidadeDominio> clientes = dao.consultar(filtroCli);
        
        if (!clientes.isEmpty()) {
            int lastId = clientes.get(clientes.size() - 1).getId(); 
            Cliente logado = (Cliente) dao.consultarPorId(lastId);
            req.setAttribute("cliente", logado);
            req.setAttribute("bandeiras", dao.consultarBandeiras());
        }
        
        CupomDAO cupomDAO = new CupomDAO();
        try {
            req.setAttribute("cupons", cupomDAO.consultar(new Cupom()));
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        req.getRequestDispatcher("/WEB-INF/views/cliente/checkout.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String enderecoIdStr = req.getParameter("enderecoId");
            if (enderecoIdStr == null || enderecoIdStr.trim().isEmpty()) {
                throw new Exception("Endereço de entrega não selecionado.");
            }
            int enderecoId = Integer.parseInt(enderecoIdStr);

            ClienteDAO dao = new ClienteDAO();
            Cliente filtroCli = new Cliente(); 
            filtroCli.setRanking(null); 
            List<EntidadeDominio> clientes = dao.consultar(filtroCli);
            if (clientes.isEmpty()) {
                throw new Exception("Cliente não encontrado.");
            }
            int clienteId = clientes.get(clientes.size() - 1).getId();

            Carrinho carrinho = (Carrinho) req.getSession().getAttribute("carrinho");
            if (carrinho == null || carrinho.getItens().isEmpty()) {
                throw new Exception("Carrinho vazio.");
            }

            Pedido pedido = new Pedido();
            pedido.setClienteId(clienteId);
            pedido.setEnderecoId(enderecoId);
            pedido.setSubtotal(new BigDecimal(String.valueOf(carrinho.getSubtotal())));
            pedido.setFrete(new BigDecimal(String.valueOf(carrinho.getFrete())));
            pedido.setTotal(new BigDecimal(String.valueOf(carrinho.getTotal())));
            pedido.setStatus("EM_PROCESSAMENTO");
            pedido.setDataPedido(new Date());

            List<ItemPedido> itensPedido = carrinho.getItens().stream().map(ic -> {
                ItemPedido ip = new ItemPedido();
                ip.setLivro(ic.getLivro());
                ip.setQuantidade(ic.getQuantidade());
                ip.setPrecoUnitario(new BigDecimal(String.valueOf(ic.getLivro().getPrecoVenda())));
                return ip;
            }).collect(Collectors.toList());

            pedido.setItens(itensPedido);

            PedidoDAO pedidoDAO = new PedidoDAO();
            pedidoDAO.salvar(pedido);

            req.getSession().removeAttribute("carrinho");

            resp.setStatus(HttpServletResponse.SC_OK);
            resp.getWriter().write("Pedido gerado com sucesso.");
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setCharacterEncoding("UTF-8");
            resp.getWriter().write(e.getMessage());
        }
    }
}
