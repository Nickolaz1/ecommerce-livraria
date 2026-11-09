package br.com.livraria.controle;

import br.com.livraria.dao.AnaliseVendasDAO;
import br.com.livraria.dao.CupomDAO;
import br.com.livraria.dao.TrocaDAO;
import br.com.livraria.dominio.Categoria;
import br.com.livraria.dominio.Cupom;
import br.com.livraria.dominio.DadosVendaCategoria;
import br.com.livraria.dominio.EntidadeDominio;
import br.com.livraria.dominio.Troca;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

@WebServlet("/admin/analise")
public class AnaliseServlet extends HttpServlet {

    private AnaliseVendasDAO analiseDAO = new AnaliseVendasDAO();
    private TrocaDAO trocaDAO = new TrocaDAO();
    private CupomDAO cupomDAO = new CupomDAO();

    private static final String[] PALETA_CORES = {
        "#2563eb", // Azul
        "#16a34a", // Verde
        "#dc2626", // Vermelho
        "#d97706", // Amarelo/Laranja
        "#9333ea", // Roxo
        "#0891b2", // Ciano
        "#4b5563"  // Cinza
    };

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String perfil = req.getParameter("perfil");
        if ("cliente".equalsIgnoreCase(perfil)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("Acesso negado: O gráfico de análise de vendas é restrito exclusivamente ao perfil Administrador.");
            return;
        }

        String format = req.getParameter("format");
        boolean isJson = "json".equalsIgnoreCase(format) || "XMLHttpRequest".equals(req.getHeader("X-Requested-With"));

        if (isJson) {
            processarDadosJson(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/index");
        }
    }

    private void processarDadosJson(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long inicioMs = System.currentTimeMillis();

        String dataInicio = req.getParameter("dataInicio");
        String dataFim = req.getParameter("dataFim");
        String[] categoriasParam = req.getParameterValues("categorias");

        List<Integer> categoriasIds = new ArrayList<>();
        if (categoriasParam != null) {
            for (String catStr : categoriasParam) {
                if (catStr != null && !catStr.trim().isEmpty()) {
                    categoriasIds.add(Integer.parseInt(catStr.trim()));
                }
            }
        }

        List<Categoria> todasCategorias = analiseDAO.consultarTodasCategorias();
        if (categoriasIds.isEmpty()) {
            for (Categoria c : todasCategorias) {
                categoriasIds.add(c.getId());
            }
        }

        List<DadosVendaCategoria> registros = analiseDAO.consultarVendasPorCategoriaEPeriodo(dataInicio, dataFim, categoriasIds);
        int qtdPedidosPeriodo = analiseDAO.contarPedidosEntreguesPorPeriodoECategorias(dataInicio, dataFim, categoriasIds);
        BigDecimal faturamentoPeriodo = analiseDAO.calcularFaturamentoEntreguePorPeriodoECategorias(dataInicio, dataFim, categoriasIds);
        BigDecimal ticketMedio = qtdPedidosPeriodo > 0
                ? faturamentoPeriodo.divide(BigDecimal.valueOf(qtdPedidosPeriodo), 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        int trocasEmAberto = 0;
        int trocasAguardandoEnvio = 0;
        for (EntidadeDominio ed : trocaDAO.consultar(new Troca())) {
            Troca t = (Troca) ed;
            if ("EM_TROCA".equalsIgnoreCase(t.getStatus())) {
                trocasEmAberto++;
            } else if ("TROCA_AUTORIZADA".equalsIgnoreCase(t.getStatus())) {
                trocasEmAberto++;
                trocasAguardandoEnvio++;
            }
        }

        List<Cupom> cuponsDisp = cupomDAO.consultarAdmin(null, null, "DISPONIVEL");
        int cuponsAtivos = cuponsDisp.size();
        int cuponsPromocionais = 0;
        int cuponsTroca = 0;
        for (Cupom c : cuponsDisp) {
            if ("PROMOCIONAL".equalsIgnoreCase(c.getTipo())) cuponsPromocionais++;
            else cuponsTroca++;
        }

        SortedSet<String> mesesSet = new TreeSet<>();
        for (DadosVendaCategoria d : registros) {
            mesesSet.add(d.getPeriodo());
        }

        try {
            if (dataInicio != null && dataInicio.length() >= 7 && dataFim != null && dataFim.length() >= 7) {
                java.time.YearMonth ymIni = java.time.YearMonth.parse(dataInicio.substring(0, 7));
                java.time.YearMonth ymFim = java.time.YearMonth.parse(dataFim.substring(0, 7));
                if (!ymFim.isBefore(ymIni)) {
                    java.time.YearMonth curr = ymIni;
                    int safety = 0;
                    while (!curr.isAfter(ymFim) && safety < 36) {
                        mesesSet.add(curr.toString());
                        curr = curr.plusMonths(1);
                        safety++;
                    }
                }
            }
        } catch (Exception ignored) {}

        List<String> meses = new ArrayList<>(mesesSet);

        Map<Integer, Map<String, BigDecimal>> vendasPorCat = new HashMap<>();
        for (DadosVendaCategoria d : registros) {
            vendasPorCat.computeIfAbsent(d.getCategoriaId(), k -> new HashMap<>())
                        .put(d.getPeriodo(), d.getTotalVendas());
        }

        StringBuilder json = new StringBuilder();
        json.append("{");

        long tempoRespostaMs = System.currentTimeMillis() - inicioMs;
        json.append("\"tempoRespostaMs\": ").append(tempoRespostaMs).append(",");
        json.append("\"qtdPedidosPeriodo\": ").append(qtdPedidosPeriodo).append(",");
        json.append("\"faturamentoPeriodo\": ").append(faturamentoPeriodo.toString()).append(",");
        json.append("\"ticketMedio\": ").append(ticketMedio.toString()).append(",");
        json.append("\"trocasEmAberto\": ").append(trocasEmAberto).append(",");
        json.append("\"trocasAguardandoEnvio\": ").append(trocasAguardandoEnvio).append(",");
        json.append("\"cuponsAtivos\": ").append(cuponsAtivos).append(",");
        json.append("\"cuponsPromocionais\": ").append(cuponsPromocionais).append(",");
        json.append("\"cuponsTroca\": ").append(cuponsTroca).append(",");

        json.append("\"periodos\": [");
        for (int i = 0; i < meses.size(); i++) {
            json.append("\"").append(meses.get(i)).append("\"");
            if (i < meses.size() - 1) json.append(",");
        }
        json.append("],");

        json.append("\"series\": [");
        int corIdx = 0;
        int seriesCount = 0;

        for (Categoria c : todasCategorias) {
            if (!categoriasIds.contains(c.getId())) continue;

            if (seriesCount > 0) json.append(",");
            seriesCount++;

            String cor = PALETA_CORES[corIdx % PALETA_CORES.length];
            corIdx++;

            json.append("{");
            json.append("\"id\": ").append(c.getId()).append(",");
            json.append("\"nome\": \"").append(c.getNome()).append("\",");
            json.append("\"cor\": \"").append(cor).append("\",");
            json.append("\"valores\": [");

            Map<String, BigDecimal> mesesCat = vendasPorCat.getOrDefault(c.getId(), Collections.emptyMap());
            for (int j = 0; j < meses.size(); j++) {
                String mes = meses.get(j);
                BigDecimal val = mesesCat.getOrDefault(mes, BigDecimal.ZERO);
                json.append(val.toString());
                if (j < meses.size() - 1) json.append(",");
            }
            json.append("]}");
        }
        json.append("]");

        json.append("}");

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(json.toString());
    }
}
