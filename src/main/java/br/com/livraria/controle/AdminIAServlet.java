package br.com.livraria.controle;

import br.com.livraria.dao.ChatbotDAO;
import br.com.livraria.dominio.ChatFeedback;
import br.com.livraria.dominio.VersaoModeloIA;
import br.com.livraria.service.DatasetTreinamentoService;
import br.com.livraria.service.OllamaClientService;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet(urlPatterns = {
    "/admin/ia",
    "/admin/ia/exportar-dataset",
    "/admin/ia/registrar-versao",
    "/admin/ia/status"
})
public class AdminIAServlet extends HttpServlet {

    private final ChatbotDAO chatbotDAO = new ChatbotDAO();
    private final DatasetTreinamentoService datasetService = new DatasetTreinamentoService();
    private final OllamaClientService ollamaService = new OllamaClientService();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        if ("cliente".equalsIgnoreCase(req.getParameter("perfil"))) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("Acesso negado: O painel de IA e treinamento é restrito exclusivamente ao perfil Administrador.");
            return;
        }

        String path = req.getServletPath();
        if ("/admin/ia/exportar-dataset".equals(path)) {
            DatasetTreinamentoService.ResultadoDataset ds = datasetService.gerarDatasetJsonl();
            resp.setContentType("application/x-ndjson; charset=UTF-8");
            resp.setHeader("Content-Disposition", "attachment; filename=\"dataset_treino_livraria.jsonl\"");
            resp.getOutputStream().write(ds.jsonl.getBytes(StandardCharsets.UTF_8));
            return;
        }

        if ("/admin/ia/status".equals(path)) {
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(gson.toJson(ollamaService.verificarStatus()));
            return;
        }

        // GET /admin/ia
        OllamaClientService.StatusOllama statusOllama = ollamaService.verificarStatus();
        DatasetTreinamentoService.ResultadoDataset ds = datasetService.gerarDatasetJsonl();
        List<ChatFeedback> feedbacks = chatbotDAO.listarTodosFeedbacksDetalhados();
        List<VersaoModeloIA> versoes = chatbotDAO.listarVersoesModelo();
        VersaoModeloIA versaoAtiva = chatbotDAO.consultarVersaoAtiva();

        long totalUtil = feedbacks.stream().filter(f -> "UTIL".equalsIgnoreCase(f.getAvaliacao())).count();
        long totalNaoUtil = feedbacks.stream().filter(f -> "NAO_UTIL".equalsIgnoreCase(f.getAvaliacao())).count();

        // Prévia das primeiras 6 linhas do JSONL para inspeção visual ao vivo
        String[] linhas = ds.jsonl.split("\n");
        StringBuilder preview = new StringBuilder();
        for (int i = 0; i < Math.min(6, linhas.length); i++) {
            preview.append(linhas[i]).append("\n");
        }

        req.setAttribute("statusOllama", statusOllama);
        req.setAttribute("datasetStats", ds);
        req.setAttribute("datasetPreview", preview.toString());
        req.setAttribute("feedbacks", feedbacks);
        req.setAttribute("totalUtil", totalUtil);
        req.setAttribute("totalNaoUtil", totalNaoUtil);
        req.setAttribute("versoes", versoes);
        req.setAttribute("versaoAtiva", versaoAtiva);

        req.getRequestDispatcher("/WEB-INF/views/admin/ia.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        if ("/admin/ia/registrar-versao".equals(req.getServletPath())) {
            try {
                DatasetTreinamentoService.ResultadoDataset ds = datasetService.gerarDatasetJsonl();

                VersaoModeloIA v = new VersaoModeloIA();
                v.setVersao(req.getParameter("versao"));
                v.setModeloBase(req.getParameter("modelo_base"));
                String nomeOllama = req.getParameter("nome_modelo_ollama");
                v.setNomeModeloOllama(nomeOllama != null && !nomeOllama.trim().isEmpty() ? nomeOllama.trim() : ollamaService.getModelName());
                v.setTotalExemplosTreino(ds.totalExemplos);
                v.setQtdVendasUsadas(ds.totalVendasEfetivadas);
                v.setQtdFeedbacksUsados(ds.totalFeedbacks);

                String li = req.getParameter("loss_inicial");
                String lf = req.getParameter("loss_final");
                if (li != null && !li.trim().isEmpty()) {
                    v.setLossInicial(new BigDecimal(li.trim().replace(",", ".")));
                }
                if (lf != null && !lf.trim().isEmpty()) {
                    v.setLossFinal(new BigDecimal(lf.trim().replace(",", ".")));
                }
                v.setObservacoes(req.getParameter("observacoes"));

                boolean marcarIncorporados = "true".equalsIgnoreCase(req.getParameter("marcar_incorporados"))
                    || "on".equalsIgnoreCase(req.getParameter("marcar_incorporados"));

                chatbotDAO.registrarNovaVersaoModelo(v, marcarIncorporados);
                resp.sendRedirect(req.getContextPath() + "/admin/ia?sucesso=versao_registrada");
            } catch (Exception e) {
                e.printStackTrace();
                resp.sendRedirect(req.getContextPath() + "/admin/ia?erro=" + java.net.URLEncoder.encode(e.getMessage() != null ? e.getMessage() : "Erro ao registrar versão", "UTF-8"));
            }
        }
    }
}
