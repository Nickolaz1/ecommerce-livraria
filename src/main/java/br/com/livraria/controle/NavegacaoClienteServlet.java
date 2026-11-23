package br.com.livraria.controle;

import br.com.livraria.dao.ChatbotDAO;
import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.NotificacaoDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dao.PreferenciaClienteDAO;
import br.com.livraria.dao.TrocaDAO;
import br.com.livraria.dominio.ChatConversa;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Notificacao;
import br.com.livraria.dominio.Pedido;
import br.com.livraria.dominio.Troca;
import br.com.livraria.dominio.VersaoModeloIA;
import br.com.livraria.service.OllamaClientService;
import br.com.livraria.service.PerfilLeitorService;
import br.com.livraria.util.ClienteSessaoUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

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
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();
        ClienteDAO dao = new ClienteDAO();
        Cliente filtroCli = new Cliente();
        filtroCli.setRanking(null);
        List<EntidadeDominio> clientes = dao.consultar(filtroCli);
        int clienteLogadoId = ClienteSessaoUtil.obterClienteAtivoId(req);

        if ("/cliente/cadastro".equals(path)) {
            req.setAttribute("bandeiras", dao.consultarBandeiras());
        } else if ("/cliente/cupons".equals(path)) {
            CupomDAO cupomDAO = new CupomDAO();
            Cupom filtro = new Cupom();
            filtro.setClienteId(clienteLogadoId);
            try {
                List<EntidadeDominio> cupons = cupomDAO.consultar(filtro);
                req.setAttribute("cupons", cupons);
            } catch (Exception e) {
                e.printStackTrace();
            }
        } else if ("/cliente/pedidos".equals(path)) {
            PedidoDAO pDao = new PedidoDAO();
            Pedido filtroP = new Pedido();
            filtroP.setClienteId(clienteLogadoId);
            try {
                List<EntidadeDominio> peds = pDao.consultar(filtroP);
                req.setAttribute("pedidos", peds);

                // Carregar notificações do cliente (RNF0046)
                NotificacaoDAO notifDAO = new NotificacaoDAO();
                Notificacao fNotif = new Notificacao();
                fNotif.setClienteId(clienteLogadoId);
                req.setAttribute("notificacoes", notifDAO.consultar(fNotif));
            } catch(Exception e) {
                e.printStackTrace();
            }
        } else if ("/cliente/conta".equals(path)) {
            Cliente logado = dao.consultarPorId(clienteLogadoId);
            PreferenciaClienteDAO prefDAO = new PreferenciaClienteDAO();
            req.setAttribute("cliente", logado);
            req.setAttribute("todosClientes", clientes);
            req.setAttribute("bandeiras", dao.consultarBandeiras());
            req.setAttribute("preferencias", prefDAO.consultarPorClienteId(clienteLogadoId));
            req.setAttribute("todasCategorias", prefDAO.listarTodasCategorias());
        } else if ("/cliente/chatbot".equals(path)) {
            PerfilLeitorService perfilService = new PerfilLeitorService();
            PerfilLeitorService.PerfilLeitor perfil = perfilService.construirPerfil(clienteLogadoId);

            ChatbotDAO chatbotDAO = new ChatbotDAO();
            ChatConversa conversa = null;
            Object convSessao = req.getSession().getAttribute("chatConversaAtivaId");
            if (convSessao instanceof Integer) {
                conversa = chatbotDAO.consultarConversaPorId((Integer) convSessao, clienteLogadoId);
            }
            if (conversa == null) {
                conversa = chatbotDAO.obterUltimaOuCriarConversa(clienteLogadoId);
                if (conversa != null && conversa.getId() != null) {
                    req.getSession().setAttribute("chatConversaAtivaId", conversa.getId());
                }
            }

            OllamaClientService ollamaService = new OllamaClientService();
            OllamaClientService.StatusOllama statusOllama = ollamaService.verificarStatus();
            VersaoModeloIA versaoAtiva = chatbotDAO.consultarVersaoAtiva();

            req.setAttribute("cliente", perfil.getCliente());
            req.setAttribute("perfil", perfil);
            req.setAttribute("conversa", conversa);
            req.setAttribute("statusOllama", statusOllama);
            req.setAttribute("versaoModelo", versaoAtiva);
        } else if ("/cliente/trocas".equals(path)) {
            PedidoDAO pDao = new PedidoDAO();
            Pedido filtroP = new Pedido();
            filtroP.setClienteId(clienteLogadoId);
            List<EntidadeDominio> todosPedidos = pDao.consultar(filtroP);

            // Filtra apenas os pedidos com status ENTREGUE para o select de troca (RN0043)
            java.util.List<Pedido> pedidosEntregues = new java.util.ArrayList<>();
            for (EntidadeDominio ed : todosPedidos) {
                Pedido p = (Pedido) ed;
                if ("ENTREGUE".equalsIgnoreCase(p.getStatus())) {
                    pedidosEntregues.add(p);
                }
            }
            req.setAttribute("pedidos", pedidosEntregues);

            // Se veio pedidoId na URL a partir do botão "Solicitar Troca" de Meus Pedidos
            String pedidoIdParam = req.getParameter("pedidoId");
            if (pedidoIdParam != null && !pedidoIdParam.trim().isEmpty()) {
                try {
                    int pid = Integer.parseInt(pedidoIdParam.trim());
                    Pedido pedSel = (Pedido) pDao.consultarPorId(pid);
                    if (pedSel != null) {
                        if ("ENTREGUE".equalsIgnoreCase(pedSel.getStatus())) {
                            req.setAttribute("pedidoSelecionado", pedSel);
                        } else {
                            req.setAttribute("erro_troca_bloqueada", "Não é permitido solicitar troca para o Pedido #" + pedSel.getId() + " pois seu status atual é " + pedSel.getStatus() + ". Somente pedidos com status ENTREGUE podem receber solicitação de troca.");
                        }
                    }
                } catch (Exception ignored) {}
            } else if (!pedidosEntregues.isEmpty()) {
                req.setAttribute("pedidoSelecionado", pedidosEntregues.get(0));
            }

            TrocaDAO tDao = new TrocaDAO();
            Troca filtroT = new Troca();
            filtroT.setClienteId(clienteLogadoId);
            List<EntidadeDominio> trocas = tDao.consultar(filtroT);
            req.setAttribute("trocas", trocas);

            NotificacaoDAO notifDAO = new NotificacaoDAO();
            Notificacao fNotif = new Notificacao();
            fNotif.setClienteId(clienteLogadoId);
            req.setAttribute("notificacoes", notifDAO.consultar(fNotif));
        }

        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
