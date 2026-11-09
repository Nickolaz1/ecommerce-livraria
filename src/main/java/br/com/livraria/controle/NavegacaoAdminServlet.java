package br.com.livraria.controle;

import br.com.livraria.dao.AnaliseVendasDAO;
import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dao.TrocaDAO;
import br.com.livraria.dominio.Categoria;
import br.com.livraria.dominio.Cliente;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Livro;
import br.com.livraria.dominio.Pedido;
import br.com.livraria.dominio.Troca;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

@WebServlet(urlPatterns = {
    "/admin/index",
    "/admin/pedidos",
    "/admin/trocas",
    "/admin/cupons"
})
public class NavegacaoAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();
        
        ClienteDAO cliDAO = new ClienteDAO();
        Cliente filtroCli = new Cliente();
        filtroCli.setRanking(null);
        List<EntidadeDominio> todosClientes = cliDAO.consultar(filtroCli);
        req.setAttribute("clientes", todosClientes);

        if ("/admin/index".equals(path)) {
            String perfil = req.getParameter("perfil");
            if ("cliente".equalsIgnoreCase(perfil)) {
                resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                resp.getWriter().write("Acesso negado: O gráfico de análise de vendas é restrito exclusivamente ao perfil Administrador.");
                return;
            }
            try {
                AnaliseVendasDAO analiseDAO = new AnaliseVendasDAO();
                List<Categoria> categorias = analiseDAO.consultarTodasCategorias();
                req.setAttribute("categorias", categorias);

                List<Integer> catIds = new ArrayList<>();
                for (Categoria c : categorias) {
                    catIds.add(c.getId());
                }

                int qtdVendasPeriodo = analiseDAO.contarPedidosEntreguesPorPeriodoECategorias("2026-01-01", "2026-10-31", catIds);
                BigDecimal faturamentoEntregue = analiseDAO.calcularFaturamentoEntreguePorPeriodoECategorias("2026-01-01", "2026-10-31", catIds);
                BigDecimal ticketMedio = qtdVendasPeriodo > 0
                        ? faturamentoEntregue.divide(BigDecimal.valueOf(qtdVendasPeriodo), 2, RoundingMode.HALF_UP)
                        : BigDecimal.ZERO;

                req.setAttribute("kpiVendasPeriodo", qtdVendasPeriodo);
                req.setAttribute("kpiFaturamentoEntregue", faturamentoEntregue);
                req.setAttribute("kpiTicketMedio", ticketMedio);

                TrocaDAO tDao = new TrocaDAO();
                int trocasAberto = 0;
                int trocasAguardando = 0;
                for (EntidadeDominio ed : tDao.consultar(new Troca())) {
                    Troca t = (Troca) ed;
                    if ("EM_TROCA".equalsIgnoreCase(t.getStatus())) {
                        trocasAberto++;
                    } else if ("TROCA_AUTORIZADA".equalsIgnoreCase(t.getStatus())) {
                        trocasAberto++;
                        trocasAguardando++;
                    }
                }
                req.setAttribute("kpiTrocasAberto", trocasAberto);
                req.setAttribute("kpiTrocasAguardando", trocasAguardando);

                CupomDAO cupomDAO = new CupomDAO();
                List<Cupom> cuponsDisp = cupomDAO.consultarAdmin(null, null, "DISPONIVEL");
                int cuponsPromo = 0;
                int cuponsTroca = 0;
                for (Cupom c : cuponsDisp) {
                    if ("PROMOCIONAL".equalsIgnoreCase(c.getTipo())) cuponsPromo++;
                    else cuponsTroca++;
                }
                req.setAttribute("kpiCuponsAtivos", cuponsDisp.size());
                req.setAttribute("kpiCuponsPromo", cuponsPromo);
                req.setAttribute("kpiCuponsTroca", cuponsTroca);

                PedidoDAO pDao = new PedidoDAO();
                List<EntidadeDominio> pedidos = pDao.consultar(new Pedido());
                req.setAttribute("ultimosPedidos", pedidos);

                LivroDAO lDao = new LivroDAO();
                List<EntidadeDominio> livros = lDao.consultar(new Livro());
                req.setAttribute("livrosDestaque", livros);
            } catch (Exception e) {
                e.printStackTrace();
            }
        } else if ("/admin/pedidos".equals(path)) {
            PedidoDAO pDao = new PedidoDAO();
            try {
                Pedido filtro = new Pedido();
                String statusParam = req.getParameter("status");
                if (statusParam != null && !statusParam.trim().isEmpty() && !statusParam.equals("Todos os status")) {
                    filtro.setStatus(statusParam.trim());
                }
                String clienteIdParam = req.getParameter("clienteId");
                if (clienteIdParam != null && !clienteIdParam.trim().isEmpty()) {
                    try {
                        filtro.setClienteId(Integer.parseInt(clienteIdParam.trim()));
                    } catch (NumberFormatException ignored) {}
                }
                List<EntidadeDominio> pedidos = pDao.consultar(filtro);
                req.setAttribute("pedidos", pedidos);
            } catch(Exception e) {
                e.printStackTrace();
            }
        } else if ("/admin/trocas".equals(path)) {
            TrocaDAO tDao = new TrocaDAO();
            try {
                Integer clienteId = null;
                String cidParam = req.getParameter("clienteId");
                if (cidParam != null && !cidParam.trim().isEmpty()) {
                    try {
                        clienteId = Integer.parseInt(cidParam.trim());
                    } catch (NumberFormatException ignored) {}
                }
                String statusParam = req.getParameter("status");
                String dataInicio = req.getParameter("dataInicio");
                String dataFim = req.getParameter("dataFim");

                List<EntidadeDominio> trocas = tDao.consultarComFiltros(null, null, clienteId, statusParam, dataInicio, dataFim);
                req.setAttribute("trocas", trocas);
            } catch(Exception e) {
                e.printStackTrace();
            }
        } else if ("/admin/cupons".equals(path)) {
            CupomDAO cDao = new CupomDAO();
            try {
                Integer clienteId = null;
                String cidParam = req.getParameter("clienteId");
                if (cidParam != null && !cidParam.trim().isEmpty()) {
                    try {
                        clienteId = Integer.parseInt(cidParam.trim());
                    } catch (NumberFormatException ignored) {}
                }
                String tipoParam = req.getParameter("tipo");
                String statusParam = req.getParameter("status");

                List<Cupom> cupons = cDao.consultarAdmin(clienteId, tipoParam, statusParam);
                req.setAttribute("cupons", cupons);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        
        String view = "/WEB-INF/views" + path + ".jsp";
        req.getRequestDispatcher(view).forward(req, resp);
    }
}
