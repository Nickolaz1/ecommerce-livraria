package br.com.livraria.controle;

import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dao.NotificacaoDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dao.TrocaDAO;
import br.com.livraria.dominio.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;

@WebServlet(urlPatterns = {
    "/cliente/trocas/solicitar",
    "/admin/trocas/autorizar",
    "/admin/trocas/receber"
})
public class TrocaServlet extends HttpServlet {

    private TrocaDAO trocaDAO = new TrocaDAO();
    private PedidoDAO pedidoDAO = new PedidoDAO();
    private LivroDAO livroDAO = new LivroDAO();
    private CupomDAO cupomDAO = new CupomDAO();
    private NotificacaoDAO notificacaoDAO = new NotificacaoDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        try {
            if ("/cliente/trocas/solicitar".equals(path)) {
                solicitarTroca(req, resp);
            } else if ("/admin/trocas/autorizar".equals(path)) {
                autorizarTroca(req, resp);
            } else if ("/admin/trocas/receber".equals(path)) {
                receberTroca(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                resp.setCharacterEncoding("UTF-8");
                resp.getWriter().write(e.getMessage());
                return;
            }
            req.getSession().setAttribute("erro_troca", e.getMessage());
            String referer = req.getHeader("Referer");
            resp.sendRedirect(referer != null ? referer : req.getContextPath() + "/cliente/trocas");
        }
    }

    private void solicitarTroca(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        int pedidoId = Integer.parseInt(req.getParameter("pedidoId"));
        String tipo = req.getParameter("tipo"); // "ITEM" ou "COMPRA_INTEIRA"
        String motivo = req.getParameter("motivo");
        String descricao = req.getParameter("descricao");

        Pedido pedido = (Pedido) pedidoDAO.consultarPorId(pedidoId);
        if (pedido == null) {
            throw new Exception("Pedido #" + pedidoId + " não encontrado.");
        }

        if (!"ENTREGUE".equalsIgnoreCase(pedido.getStatus())) {
            throw new Exception("Não é permitido solicitar troca para pedidos que não estejam com status ENTREGUE. Status atual: " + pedido.getStatus());
        }

        Troca troca = new Troca();
        troca.setPedidoId(pedidoId);
        troca.setClienteId(pedido.getClienteId());
        troca.setTipo(tipo != null && !tipo.trim().isEmpty() ? tipo : "ITEM");
        troca.setStatus("EM_TROCA");
        troca.setMotivo(motivo != null && !motivo.trim().isEmpty() ? motivo : "Outro motivo");
        troca.setDescricao(descricao);

        List<ItemTroca> itensTroca = new ArrayList<>();
        BigDecimal totalTroca = BigDecimal.ZERO;

        if ("COMPRA_INTEIRA".equalsIgnoreCase(tipo)) {
            // Troca de toda a compra
            for (ItemPedido ip : pedido.getItens()) {
                ItemTroca it = new ItemTroca();
                it.setItemPedidoId(ip.getId());
                it.setLivro(ip.getLivro());
                it.setQuantidade(ip.getQuantidade());
                it.setPrecoUnitario(ip.getPrecoUnitario());
                itensTroca.add(it);
                totalTroca = totalTroca.add(it.getSubtotal());
            }
        } else {
            // Troca de um item individual
            String livroIdStr = req.getParameter("livroId");
            int livroId = (livroIdStr != null && !livroIdStr.trim().isEmpty()) ? Integer.parseInt(livroIdStr) : pedido.getItens().get(0).getLivro().getId();
            
            ItemPedido ip = pedido.getItens().stream()
                    .filter(i -> i.getLivro().getId().equals(livroId))
                    .findFirst().orElse(null);

            if (ip == null) {
                throw new Exception("Livro selecionado não pertence a este pedido.");
            }

            int quantidade = 1;
            String qtdeStr = req.getParameter("quantidade");
            if (qtdeStr != null && !qtdeStr.trim().isEmpty()) {
                quantidade = Math.min(Integer.parseInt(qtdeStr), ip.getQuantidade());
            }

            ItemTroca it = new ItemTroca();
            it.setItemPedidoId(ip.getId());
            it.setLivro(ip.getLivro());
            it.setQuantidade(quantidade);
            it.setPrecoUnitario(ip.getPrecoUnitario());
            itensTroca.add(it);
            totalTroca = totalTroca.add(it.getSubtotal());
        }

        troca.setItens(itensTroca);
        troca.setValorTotal(totalTroca);

        trocaDAO.salvar(troca);
        pedidoDAO.atualizarStatus(pedidoId, "EM_TROCA");
        br.com.livraria.util.LogTransacaoUtil.registrar("CLIENTE_ID_" + pedido.getClienteId(), "INSERT", "Troca", "Solicitação de troca #" + troca.getId() + " para o pedido #" + pedidoId + " (status EM_TROCA)");

        if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"trocaId\": " + troca.getId() + "}");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/cliente/trocas");
    }

    private void autorizarTroca(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        int trocaId = Integer.parseInt(req.getParameter("trocaId"));
        Troca troca = trocaDAO.consultarPorId(trocaId);
        if (troca == null) {
            throw new Exception("Troca #" + trocaId + " não encontrada.");
        }

        trocaDAO.autorizarTroca(trocaId);
        pedidoDAO.atualizarStatus(troca.getPedidoId(), "TROCA_AUTORIZADA");
        br.com.livraria.util.LogTransacaoUtil.registrar("ADMINISTRADOR", "UPDATE", "Troca/Pedido", "Troca #" + trocaId + " e Pedido #" + troca.getPedidoId() + " alterados para TROCA_AUTORIZADA");

        // RNF0046: Gerar notificação ao cliente quando a troca for autorizada
        Notificacao notif = new Notificacao(
            troca.getClienteId(),
            "Troca Autorizada",
            "Sua solicitação de troca #" + trocaId + " do pedido #" + troca.getPedidoId() + 
            " foi autorizada. Por favor, envie o produto para a livraria para conclusão do processo."
        );
        notificacaoDAO.salvar(notif);

        if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true}");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/admin/trocas");
    }

    private void receberTroca(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        int trocaId = Integer.parseInt(req.getParameter("trocaId"));
        Troca troca = trocaDAO.consultarPorId(trocaId);
        if (troca == null) {
            throw new Exception("Troca #" + trocaId + " não encontrada.");
        }

        // 1. RF0044 / RF0054: Realizar a reentrada dos itens trocados no estoque (se confirmado pelo admin)
        boolean retornarAoEstoque = !"false".equalsIgnoreCase(req.getParameter("retornarEstoque"));
        if (retornarAoEstoque) {
            for (ItemTroca it : troca.getItens()) {
                livroDAO.reentrarEstoque(it.getLivro().getId(), it.getQuantidade());
                br.com.livraria.util.LogTransacaoUtil.registrar("ADMINISTRADOR", "UPDATE", "Estoque", "Reentrada de " + it.getQuantidade() + " un. do livro ID " + it.getLivro().getId() + " (Troca #" + trocaId + ")");
            }
        }

        // 2. RF0044: Gerar cupom de troca e disponibilizá-lo ao cliente
        Cupom cupomTroca = new Cupom();
        cupomTroca.setCodigo("TROCA" + (System.currentTimeMillis() % 1000000));
        cupomTroca.setTipo("TROCA");
        cupomTroca.setTipoDesconto("VALOR");
        cupomTroca.setValor(troca.getValorTotal().doubleValue());
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.YEAR, 1);
        cupomTroca.setValidade(cal.getTime());
        cupomTroca.setUsado(false);
        cupomTroca.setClienteId(troca.getClienteId());

        cupomDAO.salvar(cupomTroca);

        // 3. Atualizar status da troca para TROCADO e vincular cupom
        trocaDAO.confirmarRecebimento(trocaId, cupomTroca.getId());

        // Atualizar status do pedido para TROCADO
        pedidoDAO.atualizarStatus(troca.getPedidoId(), "TROCADO");
        br.com.livraria.util.LogTransacaoUtil.registrar("ADMINISTRADOR", "UPDATE", "Troca/Pedido", "Troca #" + trocaId + " recebida (TROCADO) e cupom " + cupomTroca.getCodigo() + " gerado");

        // Notificar o cliente
        Notificacao notif = new Notificacao(
            troca.getClienteId(),
            "Troca Concluída - Cupom Emitido",
            "Os itens da troca #" + trocaId + " foram recebidos. Seu cupom de troca no valor de R$ " + 
            String.format("%.2f", cupomTroca.getValor()) + " (" + cupomTroca.getCodigo() + ") já está disponível em 'Meus Cupons'!"
        );
        notificacaoDAO.salvar(notif);

        if ("XMLHttpRequest".equals(req.getHeader("X-Requested-With"))) {
            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"cupom\": \"" + cupomTroca.getCodigo() + "\"}");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/admin/trocas");
    }
}
