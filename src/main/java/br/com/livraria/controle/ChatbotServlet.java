package br.com.livraria.controle;

import br.com.livraria.dao.ChatbotDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.*;
import br.com.livraria.service.OllamaClientService;
import br.com.livraria.service.PerfilLeitorService;
import br.com.livraria.util.ClienteSessaoUtil;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;

@WebServlet(urlPatterns = {
    "/cliente/chatbot/enviar",
    "/cliente/chatbot/feedback",
    "/cliente/chatbot/nova_conversa",
    "/cliente/chatbot/status"
})
public class ChatbotServlet extends HttpServlet {

    private final ChatbotDAO chatbotDAO = new ChatbotDAO();
    private final LivroDAO livroDAO = new LivroDAO();
    private final PerfilLeitorService perfilService = new PerfilLeitorService();
    private final OllamaClientService ollamaService = new OllamaClientService();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");

        if ("/cliente/chatbot/status".equals(req.getServletPath())) {
            OllamaClientService.StatusOllama st = ollamaService.verificarStatus();
            resp.getWriter().write(gson.toJson(st));
        } else {
            resp.setStatus(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json; charset=UTF-8");
        String path = req.getServletPath();
        int clienteId = ClienteSessaoUtil.obterClienteAtivoId(req);

        if ("/cliente/chatbot/enviar".equals(path)) {
            processarEnvioMensagem(req, resp, clienteId);
        } else if ("/cliente/chatbot/feedback".equals(path)) {
            processarFeedback(req, resp, clienteId);
        } else if ("/cliente/chatbot/nova_conversa".equals(path)) {
            processarNovaConversa(req, resp, clienteId);
        }
    }

    private void processarEnvioMensagem(HttpServletRequest req, HttpServletResponse resp, int clienteId) throws IOException {
        String textoUsuario = req.getParameter("mensagem");
        if (textoUsuario == null || textoUsuario.trim().isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            JsonObject err = new JsonObject();
            err.addProperty("sucesso", false);
            err.addProperty("erro", "Digite uma mensagem antes de enviar.");
            resp.getWriter().write(gson.toJson(err));
            return;
        }
        textoUsuario = textoUsuario.trim();

        ChatConversa conversa = resolverConversaAtiva(req, clienteId);
        List<ChatMensagem> historicoAnterior = chatbotDAO.listarMensagensPorConversa(conversa.getId());

        // 1. Salva a mensagem do cliente
        ChatMensagem msgUser = new ChatMensagem();
        msgUser.setConversaId(conversa.getId());
        msgUser.setRemetente("USER");
        msgUser.setConteudo(textoUsuario);
        chatbotDAO.salvarMensagem(msgUser);

        // 2. Monta perfil híbrido do cliente + catálogo completo e consulta o modelo Ollama
        PerfilLeitorService.PerfilLeitor perfil = perfilService.construirPerfil(clienteId);
        List<Livro> catalogo = livroDAO.consultarCatalogoCompleto();
        OllamaClientService.RespostaChatbot respostaIA = ollamaService.gerarResposta(perfil, catalogo, historicoAnterior, textoUsuario);

        VersaoModeloIA versaoAtiva = chatbotDAO.consultarVersaoAtiva();
        String tagModelo = respostaIA.modeloUtilizado + (versaoAtiva != null ? " (" + versaoAtiva.getVersao() + ")" : "");

        String livrosIdsCsv = respostaIA.livrosIdentificados.stream()
            .map(l -> String.valueOf(l.getId()))
            .collect(Collectors.joining(","));

        // 3. Salva a resposta do assistente (permite avaliação útil/não útil pelo ID real!)
        ChatMensagem msgBot = new ChatMensagem();
        msgBot.setConversaId(conversa.getId());
        msgBot.setRemetente("ASSISTANT");
        msgBot.setConteudo(respostaIA.texto);
        msgBot.setLivrosRecomendadosIds(livrosIdsCsv);
        msgBot.setModeloVersao(tagModelo);
        chatbotDAO.salvarMensagem(msgBot);

        // 4. Monta resposta JSON estruturada
        JsonObject out = new JsonObject();
        out.addProperty("sucesso", respostaIA.sucesso);
        out.addProperty("conversaId", conversa.getId());
        out.addProperty("userMensagemId", msgUser.getId());
        out.addProperty("mensagemId", msgBot.getId());
        out.addProperty("texto", msgBot.getConteudo());
        out.addProperty("modeloVersao", tagModelo);
        if (respostaIA.erro != null) {
            out.addProperty("erro", respostaIA.erro);
        }

        JsonArray livrosJson = new JsonArray();
        for (Livro l : respostaIA.livrosIdentificados) {
            JsonObject lj = new JsonObject();
            lj.addProperty("id", l.getId());
            lj.addProperty("titulo", l.getTitulo());
            lj.addProperty("autor", l.getAutor() != null ? l.getAutor().getNome() : "");
            lj.addProperty("categoria", l.getCategorias() != null && !l.getCategorias().isEmpty()
                ? l.getCategorias().get(0).getNome() : "");
            lj.addProperty("preco", l.getPrecoVenda());
            lj.addProperty("precoFormatado", String.format(Locale.forLanguageTag("pt-BR"), "R$ %.2f", l.getPrecoVenda()));
            lj.addProperty("estoque", l.getQuantidadeEmEstoque());
            lj.addProperty("jaComprado", perfil.getIdsLivrosJaComprados().contains(l.getId()));
            livrosJson.add(lj);
        }
        out.add("livros", livrosJson);

        resp.getWriter().write(gson.toJson(out));
    }

    private void processarFeedback(HttpServletRequest req, HttpServletResponse resp, int clienteId) throws IOException {
        JsonObject out = new JsonObject();
        try {
            int mensagemId = Integer.parseInt(req.getParameter("mensagemId"));
            String avaliacao = req.getParameter("avaliacao");
            String comentario = req.getParameter("comentario");

            if (!"UTIL".equalsIgnoreCase(avaliacao) && !"NAO_UTIL".equalsIgnoreCase(avaliacao)) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.addProperty("sucesso", false);
                out.addProperty("erro", "Avaliação deve ser UTIL ou NAO_UTIL.");
                resp.getWriter().write(gson.toJson(out));
                return;
            }

            boolean ok = chatbotDAO.registrarFeedback(mensagemId, clienteId, avaliacao.toUpperCase(Locale.ROOT), comentario);
            out.addProperty("sucesso", ok);
            out.addProperty("mensagemId", mensagemId);
            out.addProperty("avaliacao", avaliacao.toUpperCase(Locale.ROOT));
            out.addProperty("comentario", comentario != null ? comentario.trim() : "");
            out.addProperty("pendentesTreino", chatbotDAO.contarFeedbacksPendentes());
            if (!ok) {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.addProperty("erro", "Mensagem não encontrada para o cliente ativo.");
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.addProperty("sucesso", false);
            out.addProperty("erro", "Parâmetros inválidos para registro de feedback.");
        }
        resp.getWriter().write(gson.toJson(out));
    }

    private void processarNovaConversa(HttpServletRequest req, HttpServletResponse resp, int clienteId) throws IOException {
        ChatConversa nova = chatbotDAO.criarNovaConversa(clienteId, "Nova Conversa");
        req.getSession().setAttribute("chatConversaAtivaId", nova.getId());
        JsonObject out = new JsonObject();
        out.addProperty("sucesso", true);
        out.addProperty("conversaId", nova.getId());
        resp.getWriter().write(gson.toJson(out));
    }

    private ChatConversa resolverConversaAtiva(HttpServletRequest req, int clienteId) {
        String convIdParam = req.getParameter("conversaId");
        if (convIdParam != null && !convIdParam.trim().isEmpty()) {
            try {
                ChatConversa c = chatbotDAO.consultarConversaPorId(Integer.parseInt(convIdParam.trim()), clienteId);
                if (c != null) {
                    req.getSession().setAttribute("chatConversaAtivaId", c.getId());
                    return c;
                }
            } catch (NumberFormatException ignored) {}
        }

        Object attr = req.getSession().getAttribute("chatConversaAtivaId");
        if (attr instanceof Integer) {
            ChatConversa c = chatbotDAO.consultarConversaPorId((Integer) attr, clienteId);
            if (c != null) return c;
        }

        ChatConversa c = chatbotDAO.obterUltimaOuCriarConversa(clienteId);
        req.getSession().setAttribute("chatConversaAtivaId", c.getId());
        return c;
    }
}
