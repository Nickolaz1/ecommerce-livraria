package br.com.livraria.service;

import br.com.livraria.dominio.Categoria;
import br.com.livraria.dominio.ChatMensagem;
import br.com.livraria.dominio.Livro;
import com.google.gson.*;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.time.Duration;
import java.util.*;
import java.util.stream.Collectors;

public class OllamaClientService {

    private final Gson gson = new Gson();
    private final HttpClient httpClient;
    private final String baseUrl;
    private final String modelName;
    private final int timeoutSeconds;

    public OllamaClientService() {
        this.baseUrl = obterEnv("OLLAMA_BASE_URL", "http://localhost:11434").replaceAll("/+$", "");
        this.modelName = obterEnv("OLLAMA_MODEL", "livraria-raizes");
        int t = 120;
        try {
            t = Integer.parseInt(obterEnv("OLLAMA_TIMEOUT_SEC", "120"));
        } catch (NumberFormatException ignored) {}
        this.timeoutSeconds = t;
        this.httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();
    }

    public static class StatusOllama {
        public boolean online;
        public boolean modeloDisponivel;
        public String baseUrl;
        public String modeloConfigurado;
        public List<String> modelosInstalados = new ArrayList<>();
        public String mensagem;

        public boolean isOnline() { return online; }
        public boolean isModeloDisponivel() { return modeloDisponivel; }
        public String getBaseUrl() { return baseUrl; }
        public String getModeloConfigurado() { return modeloConfigurado; }
        public List<String> getModelosInstalados() { return modelosInstalados; }
        public String getMensagem() { return mensagem; }
    }

    public static class RespostaChatbot {
        public boolean sucesso;
        public String texto;
        public String modeloUtilizado;
        public List<Livro> livrosIdentificados = new ArrayList<>();
        public String erro;
    }

    public String getBaseUrl() { return baseUrl; }
    public String getModelName() { return modelName; }

    public StatusOllama verificarStatus() {
        StatusOllama status = new StatusOllama();
        status.baseUrl = baseUrl;
        status.modeloConfigurado = modelName;

        try {
            HttpRequest req = HttpRequest.newBuilder()
                .uri(URI.create(baseUrl + "/api/tags"))
                .timeout(Duration.ofSeconds(5))
                .GET()
                .build();

            HttpResponse<String> resp = httpClient.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) {
                status.online = true;
                JsonObject root = JsonParser.parseString(resp.body()).getAsJsonObject();
                JsonArray models = root.has("models") ? root.getAsJsonArray("models") : new JsonArray();
                for (JsonElement el : models) {
                    if (el.isJsonObject() && el.getAsJsonObject().has("name")) {
                        String name = el.getAsJsonObject().get("name").getAsString();
                        status.modelosInstalados.add(name);
                        if (name.equalsIgnoreCase(modelName) || name.toLowerCase(Locale.ROOT).startsWith(modelName.toLowerCase(Locale.ROOT) + ":")) {
                            status.modeloDisponivel = true;
                        }
                    }
                }
                if (status.modeloDisponivel) {
                    status.mensagem = "Ollama online e modelo '" + modelName + "' pronto para uso.";
                } else {
                    status.mensagem = "Ollama online, mas o modelo '" + modelName + "' ainda está carregando ou não foi importado.";
                }
            } else {
                status.online = false;
                status.mensagem = "Ollama respondeu com HTTP " + resp.statusCode();
            }
        } catch (Exception e) {
            status.online = false;
            status.mensagem = "Não foi possível conectar ao Ollama em " + baseUrl + " (" + e.getMessage() + ")";
        }
        return status;
    }

    public RespostaChatbot gerarResposta(
            PerfilLeitorService.PerfilLeitor perfil,
            List<Livro> catalogo,
            List<ChatMensagem> historico,
            String mensagemUsuario) {

        RespostaChatbot resultado = new RespostaChatbot();
        resultado.modeloUtilizado = modelName;

        try {
            JsonObject payload = new JsonObject();
            payload.addProperty("model", modelName);
            payload.addProperty("stream", false);

            JsonObject options = new JsonObject();
            options.addProperty("temperature", 0.35);
            options.addProperty("top_p", 0.9);
            options.addProperty("num_ctx", 2048);
            options.addProperty("num_predict", 180);
            payload.add("options", options);
            payload.addProperty("keep_alive", "24h");

            JsonArray messages = new JsonArray();

            JsonObject sysMsg = new JsonObject();
            sysMsg.addProperty("role", "system");
            sysMsg.addProperty("content", montarSystemPrompt(perfil, catalogo, mensagemUsuario));
            messages.add(sysMsg);

            if (historico != null && !historico.isEmpty()) {
                int inicio = Math.max(0, historico.size() - 2);
                for (int i = inicio; i < historico.size(); i++) {
                    ChatMensagem m = historico.get(i);
                    String txtHist = m.getConteudo() != null ? m.getConteudo() : "";
                    if (txtHist.length() > 160) {
                        txtHist = txtHist.substring(0, 157) + "...";
                    }
                    JsonObject histMsg = new JsonObject();
                    histMsg.addProperty("role", "USER".equalsIgnoreCase(m.getRemetente()) ? "user" : "assistant");
                    histMsg.addProperty("content", txtHist);
                    messages.add(histMsg);
                }
            }

            JsonObject userMsg = new JsonObject();
            userMsg.addProperty("role", "user");
            userMsg.addProperty("content", mensagemUsuario);
            messages.add(userMsg);

            payload.add("messages", messages);

            HttpRequest req = HttpRequest.newBuilder()
                .uri(URI.create(baseUrl + "/api/chat"))
                .timeout(Duration.ofSeconds(timeoutSeconds))
                .header("Content-Type", "application/json; charset=UTF-8")
                .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(payload), StandardCharsets.UTF_8))
                .build();

            HttpResponse<String> resp = httpClient.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) {
                JsonObject jsonResp = JsonParser.parseString(resp.body()).getAsJsonObject();
                String texto = "";
                if (jsonResp.has("message") && jsonResp.getAsJsonObject("message").has("content")) {
                    texto = jsonResp.getAsJsonObject("message").get("content").getAsString().trim();
                }
                if (texto.isEmpty()) {
                    resultado.sucesso = false;
                    resultado.erro = "O modelo retornou uma resposta vazia.";
                    resultado.texto = "Desculpe, não consegui gerar uma resposta agora. Tente reformular sua pergunta.";
                    return resultado;
                }

                resultado.sucesso = true;
                resultado.texto = texto;
                resultado.livrosIdentificados = identificarLivrosMencionados(texto, catalogo);
                return resultado;
            } else {
                resultado.sucesso = false;
                resultado.erro = "Erro HTTP " + resp.statusCode() + " do Ollama: " + resp.body();
                resultado.texto = "O serviço de IA local (Ollama) está inicializando o modelo '" + modelName
                    + "' ou retornou erro (" + resp.statusCode() + "). Aguarde alguns instantes e tente novamente.";
                return resultado;
            }
        } catch (Exception e) {
            resultado.sucesso = false;
            resultado.erro = e.getMessage();
            resultado.texto = "Não foi possível consultar o modelo de IA em " + baseUrl
                + ". Verifique se o container/serviço Ollama está em execução com o modelo '" + modelName + "'.";
            return resultado;
        }
    }

    private String montarSystemPrompt(PerfilLeitorService.PerfilLeitor perfil, List<Livro> catalogo, String mensagemUsuario) {
        StringBuilder sb = new StringBuilder();
        sb.append("Você é o Assistente Literário da Livraria Raízes (PT-BR). Seja cordial, direto e objetivo.\n");
        sb.append("Regras: cite apenas livros da lista abaixo com título e preço exatos; personalize pelo perfil do cliente; não recomende como novidade livros já comprados.\n\n");

        sb.append("PERFIL:\n");
        sb.append(perfil.resumirParaPrompt()).append("\n");

        List<Livro> selecionados = selecionarLivrosRelevantes(perfil, catalogo, mensagemUsuario, 4);
        sb.append("CATÁLOGO RELEVANTE EM ESTOQUE:\n");
        for (Livro l : selecionados) {
            String cats = l.getCategorias() != null
                ? l.getCategorias().stream().map(Categoria::getNome).collect(Collectors.joining(", "))
                : "";
            String autor = l.getAutor() != null ? l.getAutor().getNome() : "";
            String editora = l.getEditora() != null ? l.getEditora().getNome() : "";
            String jaComprou = perfil.getIdsLivrosJaComprados().contains(l.getId()) ? " [JÁ COMPRADO]" : "";
            String sinopse = l.getSinopse() != null ? l.getSinopse() : "";
            if (sinopse.length() > 95) {
                sinopse = sinopse.substring(0, 92) + "...";
            }

            sb.append("- ").append(l.getTitulo())
              .append(" (").append(autor).append(", ").append(editora).append(", ").append(l.getAno())
              .append(", ").append(l.getNumeroPaginas()).append("p, ").append(cats)
              .append(String.format(Locale.forLanguageTag("pt-BR"), ", R$ %.2f", l.getPrecoVenda()))
              .append(")").append(jaComprou).append(": ").append(sinopse).append("\n");
        }
        return sb.toString();
    }

    private List<Livro> selecionarLivrosRelevantes(PerfilLeitorService.PerfilLeitor perfil, List<Livro> catalogo, String mensagemUsuario, int limite) {
        if (catalogo == null || catalogo.isEmpty()) return Collections.emptyList();

        String msgNorm = normalizar(mensagemUsuario);
        Double tetoPreco = extrairTetoPreco(msgNorm);
        Set<String> catsPerfil = perfil.getCategoriasConsolidadas().stream()
            .map(this::normalizar).collect(Collectors.toSet());
        String autoresPref = perfil.getPreferenciasExplicitas() != null && perfil.getPreferenciasExplicitas().getAutoresFavoritos() != null
            ? normalizar(perfil.getPreferenciasExplicitas().getAutoresFavoritos()) : "";

        Map<Integer, Integer> scores = new HashMap<>();
        for (Livro l : catalogo) {
            int score = 0;
            String titNorm = normalizar(l.getTitulo());
            String titCurto = titNorm.contains(":") ? titNorm.substring(0, titNorm.indexOf(":")).trim() : titNorm;
            String autNorm = l.getAutor() != null ? normalizar(l.getAutor().getNome()) : "";
            boolean jaComprou = perfil.getIdsLivrosJaComprados().contains(l.getId());

            if (msgNorm.contains(titNorm) || (titCurto.length() >= 4 && msgNorm.contains(titCurto))) {
                score += 120;
            }
            if (!autNorm.isEmpty()) {
                for (String parte : autNorm.split("\\s+")) {
                    if (parte.length() >= 5 && msgNorm.contains(parte)) {
                        score += 60;
                        break;
                    }
                }
            }

            boolean matchCatPergunta = false;
            boolean matchCatPerfil = false;
            if (l.getCategorias() != null) {
                for (Categoria c : l.getCategorias()) {
                    String cn = normalizar(c.getNome());
                    for (String token : cn.split("\\s+")) {
                        if (token.length() >= 5 && msgNorm.contains(token)) {
                            matchCatPergunta = true;
                        }
                    }
                    if (catsPerfil.contains(cn)) {
                        matchCatPerfil = true;
                    }
                }
            }

            if (matchCatPergunta) score += 50;
            if (tetoPreco != null) {
                score += (l.getPrecoVenda() <= tetoPreco) ? 45 : -25;
            } else if (msgNorm.contains("barat") || msgNorm.contains("acessiv") || msgNorm.contains("econom")) {
                if (l.getPrecoVenda() <= 35.0) score += 35;
            }

            if (matchCatPerfil && !jaComprou) score += 30;
            if (!autNorm.isEmpty() && autoresPref.contains(autNorm) && !jaComprou) score += 15;
            if (jaComprou && score < 100) score -= 20;

            scores.put(l.getId(), score);
        }

        List<Livro> ordenados = new ArrayList<>(catalogo);
        ordenados.sort((a, b) -> Integer.compare(scores.getOrDefault(b.getId(), 0), scores.getOrDefault(a.getId(), 0)));
        return ordenados.subList(0, Math.min(limite, ordenados.size()));
    }

    private Double extrairTetoPreco(String msgNorm) {
        java.util.regex.Matcher m = java.util.regex.Pattern
            .compile("(?:abaixo de|menos de|ate|maximo|r\\$)\\s*(?:r\\$\\s*)?(\\d+(?:[.,]\\d+)?)")
            .matcher(msgNorm);
        if (m.find()) {
            try {
                return Double.parseDouble(m.group(1).replace(",", "."));
            } catch (NumberFormatException ignored) {}
        }
        return null;
    }

    public List<Livro> identificarLivrosMencionados(String textoResposta, List<Livro> catalogo) {
        if (textoResposta == null || textoResposta.isEmpty() || catalogo == null) {
            return Collections.emptyList();
        }
        String normResp = normalizar(textoResposta);
        List<Livro> encontrados = new ArrayList<>();

        // Ordena por tamanho de título decrescente para evitar falso positivo parcial
        List<Livro> ordenados = new ArrayList<>(catalogo);
        ordenados.sort((a, b) -> Integer.compare(b.getTitulo().length(), a.getTitulo().length()));

        Map<Integer, Integer> posicaoPorLivro = new HashMap<>();
        for (Livro l : ordenados) {
            String tituloCompleto = normalizar(l.getTitulo());
            String tituloCurto = tituloCompleto.contains(":")
                ? tituloCompleto.substring(0, tituloCompleto.indexOf(":")).trim()
                : tituloCompleto;

            int pos = normResp.indexOf(tituloCompleto);
            if (pos < 0 && tituloCurto.length() >= 4) {
                pos = normResp.indexOf(tituloCurto);
            }
            if (pos >= 0) {
                posicaoPorLivro.put(l.getId(), pos);
                encontrados.add(l);
            }
        }

        // Mantém a ordem em que os livros foram citados no texto, limitado a 6 cards
        encontrados.sort(Comparator.comparingInt(l -> posicaoPorLivro.getOrDefault(l.getId(), Integer.MAX_VALUE)));
        if (encontrados.size() > 6) {
            return encontrados.subList(0, 6);
        }
        return encontrados;
    }

    private String normalizar(String s) {
        if (s == null) return "";
        String nfd = Normalizer.normalize(s, Normalizer.Form.NFD);
        return nfd.replaceAll("\\p{InCombiningDiacriticalMarks}+", "").toLowerCase(Locale.ROOT);
    }

    private String obterEnv(String key, String defaultVal) {
        String v = System.getenv(key);
        return (v != null && !v.trim().isEmpty()) ? v.trim() : defaultVal;
    }
}
