package br.com.livraria.service;

import br.com.livraria.dao.ChatbotDAO;
import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dominio.*;
import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;

import java.util.*;
import java.util.stream.Collectors;

public class DatasetTreinamentoService {

    private final Gson gson = new Gson();
    private final ClienteDAO clienteDAO = new ClienteDAO();
    private final LivroDAO livroDAO = new LivroDAO();
    private final ChatbotDAO chatbotDAO = new ChatbotDAO();
    private final PerfilLeitorService perfilService = new PerfilLeitorService();

    private static final String SYSTEM_BASE_TREINO =
        "Você é o Assistente Literário da Livraria Raízes, especialista em recomendações personalizadas de livros, "
        + "busca no catálogo, esclarecimento de dúvidas literárias e sugestão de conteúdos complementares em português do Brasil. "
        + "Sempre considere o histórico de compras, as preferências do cliente e evite recomendar como novidade livros que ele já comprou.";

    public static class ResultadoDataset {
        public String jsonl;
        public int totalExemplos;
        public int exemplosVendas;
        public int exemplosFeedbackUtil;
        public int exemplosFeedbackCorretivo;
        public int exemplosCatalogo;
        public int totalVendasEfetivadas;
        public int totalFeedbacks;
        public int feedbacksPendentes;

        public String getJsonl() { return jsonl; }
        public int getTotalExemplos() { return totalExemplos; }
        public int getExemplosVendas() { return exemplosVendas; }
        public int getExemplosFeedbackUtil() { return exemplosFeedbackUtil; }
        public int getExemplosFeedbackCorretivo() { return exemplosFeedbackCorretivo; }
        public int getExemplosCatalogo() { return exemplosCatalogo; }
        public int getTotalVendasEfetivadas() { return totalVendasEfetivadas; }
        public int getTotalFeedbacks() { return totalFeedbacks; }
        public int getFeedbacksPendentes() { return feedbacksPendentes; }
    }

    public ResultadoDataset gerarDatasetJsonl() {
        ResultadoDataset res = new ResultadoDataset();
        StringBuilder sb = new StringBuilder();

        List<Livro> catalogo = livroDAO.consultarCatalogoCompleto();
        Cliente filtroCli = new Cliente();
        filtroCli.setRanking(null);
        List<EntidadeDominio> clientes = clienteDAO.consultar(filtroCli);

        res.totalVendasEfetivadas = chatbotDAO.contarVendasEfetivadas();
        List<ChatFeedback> todosFeedbacks = chatbotDAO.listarTodosFeedbacksDetalhados();
        res.totalFeedbacks = todosFeedbacks.size();
        res.feedbacksPendentes = (int) todosFeedbacks.stream()
            .filter(f -> !Boolean.TRUE.equals(f.getIncorporadoTreino()))
            .count();

        // 1. Exemplos supervisionados a partir das VENDAS REAIS e PREFERÊNCIAS de cada cliente
        String[] promptsRecomendacao = new String[] {
            "Quais livros você recomenda para o meu perfil?",
            "Com base nas minhas compras anteriores, o que devo ler a seguir?",
            "Sugira livros inéditos para minha estante levando em conta meus gostos."
        };

        for (EntidadeDominio ed : clientes) {
            Cliente cli = (Cliente) ed;
            PerfilLeitorService.PerfilLeitor perfil = perfilService.construirPerfil(cli.getId());
            if (perfil.getLivrosJaComprados().isEmpty() && perfil.getCategoriasConsolidadas().isEmpty()) {
                continue;
            }

            List<Livro> recomendaveis = selecionarLivrosParaPerfil(perfil, catalogo, 3);
            if (recomendaveis.isEmpty()) continue;

            String contextoPerfil = perfil.resumirParaPrompt();
            String respostaRec = montarRespostaRecomendacao(perfil, recomendaveis);

            for (int i = 0; i < promptsRecomendacao.length; i++) {
                String userPrompt = "Contexto do leitor:\n" + contextoPerfil + "\nPergunta: " + promptsRecomendacao[i];
                sb.append(criarLinhaChatML(SYSTEM_BASE_TREINO, userPrompt, respostaRec)).append("\n");
                res.exemplosVendas++;
                res.totalExemplos++;
            }

            // Exemplo de trilha / conteúdo complementar baseado nas compras do cliente
            String promptTrilha = "Contexto do leitor:\n" + contextoPerfil
                + "\nPergunta: Sugira uma trilha de leitura e conteúdos relevantes relacionados ao que eu costumo ler.";
            String respostaTrilha = montarRespostaTrilha(perfil, recomendaveis);
            sb.append(criarLinhaChatML(SYSTEM_BASE_TREINO, promptTrilha, respostaTrilha)).append("\n");
            res.exemplosVendas++;
            res.totalExemplos++;
        }

        // 2. Exemplos supervisionados a partir dos FEEDBACKS DOS USUÁRIOS (UTIL e NAO_UTIL)
        for (ChatFeedback fb : todosFeedbacks) {
            if (fb.getPerguntaUsuario() == null || fb.getRespostaAssistente() == null) continue;
            PerfilLeitorService.PerfilLeitor perfil = perfilService.construirPerfil(fb.getClienteId());
            String userPrompt = "Contexto do leitor:\n" + perfil.resumirParaPrompt() + "\nPergunta: " + fb.getPerguntaUsuario();

            if ("UTIL".equalsIgnoreCase(fb.getAvaliacao())) {
                // Reforça positivamente a resposta aprovada (peso 2 para feedback humano explícito)
                String linha = criarLinhaChatML(SYSTEM_BASE_TREINO, userPrompt, fb.getRespostaAssistente());
                sb.append(linha).append("\n");
                res.exemplosFeedbackUtil++;
                res.totalExemplos++;
            } else if ("NAO_UTIL".equalsIgnoreCase(fb.getAvaliacao())) {
                // Gera exemplo corretivo para o modelo aprender a evitar o erro apontado pelo usuário
                String respostaCorrigida = gerarRespostaCorretiva(perfil, fb, catalogo);
                sb.append(criarLinhaChatML(SYSTEM_BASE_TREINO, userPrompt, respostaCorrigida)).append("\n");
                res.exemplosFeedbackCorretivo++;
                res.totalExemplos++;
            }
        }

        // 3. Exemplos de DÚVIDAS, BUSCA e CONTEÚDOS sobre o CATÁLOGO COMPLETO
        for (Livro l : catalogo) {
            String cats = l.getCategorias().stream().map(Categoria::getNome).collect(Collectors.joining(", "));
            String autor = l.getAutor() != null ? l.getAutor().getNome() : "Desconhecido";
            String editora = l.getEditora() != null ? l.getEditora().getNome() : "Livraria Raízes";

            // Dúvida sobre sinopse, páginas e preço
            String qDuvida = "Me fale sobre o livro " + l.getTitulo() + ". Qual a sinopse, número de páginas e preço?";
            String aDuvida = String.format(Locale.US,
                "%s, escrito por %s (editora %s, %d), pertence a %s, possui %d páginas e está disponível por R$ %.2f (%d unidades em estoque). Sinopse: %s",
                l.getTitulo(), autor, editora, l.getAno(), cats, l.getNumeroPaginas(),
                l.getPrecoVenda(), l.getQuantidadeEmEstoque(), l.getSinopse()
            ).replace('.', ',');
            // Corrige apenas o preço formatado com vírgula mantendo pontos finais das frases
            aDuvida = l.getTitulo() + ", escrito por " + autor + " (editora " + editora + ", " + l.getAno() + "), pertence à categoria "
                + cats + ", possui " + l.getNumeroPaginas() + " páginas e custa R$ "
                + String.format(Locale.forLanguageTag("pt-BR"), "%.2f", l.getPrecoVenda())
                + " (" + l.getQuantidadeEmEstoque() + " unidades em estoque). Sinopse: " + l.getSinopse();

            sb.append(criarLinhaChatML(SYSTEM_BASE_TREINO, qDuvida, aDuvida)).append("\n");
            res.exemplosCatalogo++;
            res.totalExemplos++;
        }

        // Buscas por categoria e faixa de preço
        Map<String, List<Livro>> porCategoria = new LinkedHashMap<>();
        for (Livro l : catalogo) {
            for (Categoria c : l.getCategorias()) {
                porCategoria.computeIfAbsent(c.getNome(), k -> new ArrayList<>()).add(l);
            }
        }
        for (Map.Entry<String, List<Livro>> entry : porCategoria.entrySet()) {
            String catNome = entry.getKey();
            List<Livro> livrosCat = entry.getValue();
            String listaFmt = livrosCat.stream()
                .map(l -> l.getTitulo() + " (" + l.getAutor().getNome() + ", R$ "
                    + String.format(Locale.forLanguageTag("pt-BR"), "%.2f", l.getPrecoVenda()) + ")")
                .collect(Collectors.joining("; "));
            String qBusca = "Quais livros de " + catNome + " estão disponíveis no catálogo?";
            String aBusca = "Na categoria " + catNome + ", temos os seguintes títulos em estoque na Livraria Raízes: "
                + listaFmt + ". Posso detalhar a sinopse de qualquer um deles ou recomendar o ideal para o seu perfil!";
            sb.append(criarLinhaChatML(SYSTEM_BASE_TREINO, qBusca, aBusca)).append("\n");
            res.exemplosCatalogo++;
            res.totalExemplos++;
        }

        // Busca por faixa de preço acessível
        List<Livro> acessiveis = catalogo.stream()
            .filter(l -> l.getPrecoVenda() <= 35.0)
            .sorted(Comparator.comparingDouble(Livro::getPrecoVenda))
            .collect(Collectors.toList());
        if (!acessiveis.isEmpty()) {
            String listaBaratos = acessiveis.stream()
                .map(l -> l.getTitulo() + " (R$ " + String.format(Locale.forLanguageTag("pt-BR"), "%.2f", l.getPrecoVenda()) + ")")
                .collect(Collectors.joining("; "));
            sb.append(criarLinhaChatML(
                SYSTEM_BASE_TREINO,
                "Quais livros vocês têm por menos de R$ 35?",
                "Temos ótimas opções abaixo de R$ 35,00 em estoque: " + listaBaratos + ". Qual desses gêneros mais combina com o que você procura?"
            )).append("\n");
            res.exemplosCatalogo++;
            res.totalExemplos++;
        }

        res.jsonl = sb.toString();
        return res;
    }

    private List<Livro> selecionarLivrosParaPerfil(PerfilLeitorService.PerfilLeitor perfil, List<Livro> catalogo, int limite) {
        Set<String> catsAlvo = perfil.getCategoriasConsolidadas().stream()
            .map(s -> s.toLowerCase(Locale.ROOT)).collect(Collectors.toSet());
        String autoresFav = perfil.getPreferenciasExplicitas() != null && perfil.getPreferenciasExplicitas().getAutoresFavoritos() != null
            ? perfil.getPreferenciasExplicitas().getAutoresFavoritos().toLowerCase(Locale.ROOT)
            : "";

        return catalogo.stream()
            .filter(l -> !perfil.getIdsLivrosJaComprados().contains(l.getId()))
            .sorted((a, b) -> Integer.compare(pontuarLivro(b, catsAlvo, autoresFav), pontuarLivro(a, catsAlvo, autoresFav)))
            .limit(limite)
            .collect(Collectors.toList());
    }

    private int pontuarLivro(Livro l, Set<String> catsAlvo, String autoresFav) {
        int score = 0;
        for (Categoria c : l.getCategorias()) {
            if (catsAlvo.contains(c.getNome().toLowerCase(Locale.ROOT))) {
                score += 10;
            }
        }
        if (l.getAutor() != null && autoresFav.contains(l.getAutor().getNome().toLowerCase(Locale.ROOT))) {
            score += 5;
        }
        return score;
    }

    private String montarRespostaRecomendacao(PerfilLeitorService.PerfilLeitor perfil, List<Livro> recs) {
        String nome = perfil.getCliente() != null ? perfil.getCliente().getNome().split(" ")[0] : "leitor";
        String cats = String.join(", ", perfil.getCategoriasConsolidadas());
        StringBuilder sb = new StringBuilder();
        sb.append("Olá, ").append(nome).append("! Considerando seu histórico de compras e seu interesse em ")
          .append(cats.isEmpty() ? "nosso catálogo" : cats)
          .append(", selecionei obras inéditas para sua estante: ");

        for (int i = 0; i < recs.size(); i++) {
            Livro l = recs.get(i);
            sb.append(i + 1).append(") ").append(l.getTitulo())
              .append(" (").append(l.getAutor().getNome()).append(", R$ ")
              .append(String.format(Locale.forLanguageTag("pt-BR"), "%.2f", l.getPrecoVenda()))
              .append(") — ").append(l.getSinopse());
            if (i < recs.size() - 1) sb.append(" ");
        }
        sb.append(" Qual deles chamou mais sua atenção?");
        return sb.toString();
    }

    private String montarRespostaTrilha(PerfilLeitorService.PerfilLeitor perfil, List<Livro> recs) {
        String cats = String.join(" e ", perfil.getCategoriasConsolidadas().stream().limit(2).collect(Collectors.toList()));
        StringBuilder sb = new StringBuilder();
        sb.append("Para aprofundar sua jornada em ").append(cats.isEmpty() ? "literatura" : cats)
          .append(", sugiro a seguinte trilha progressiva: ");
        for (int i = 0; i < recs.size(); i++) {
            Livro l = recs.get(i);
            sb.append("Passo ").append(i + 1).append(": ").append(l.getTitulo())
              .append(" (").append(l.getAutor().getNome()).append(")");
            if (i < recs.size() - 1) sb.append("; ");
        }
        sb.append(". Como conteúdos complementares, vale explorar resenhas críticas dos autores, clubes de leitura temáticos e contextos históricos das obras para enriquecer a experiência.");
        return sb.toString();
    }

    private String gerarRespostaCorretiva(PerfilLeitorService.PerfilLeitor perfil, ChatFeedback fb, List<Livro> catalogo) {
        String perguntaLower = fb.getPerguntaUsuario().toLowerCase(Locale.ROOT);
        List<Livro> candidatos = new ArrayList<>();

        if (perguntaLower.contains("romance")) {
            candidatos = filtrarPorCategoria(catalogo, "Romance");
        } else if (perguntaLower.contains("suspense") || perguntaLower.contains("thriller") || perguntaLower.contains("mistério") || perguntaLower.contains("misterio")) {
            candidatos = filtrarPorCategoria(catalogo, "Suspense");
        } else if (perguntaLower.contains("barato") || perguntaLower.contains("ficção") || perguntaLower.contains("ficcao")) {
            candidatos = catalogo.stream()
                .filter(l -> l.getCategorias().stream().anyMatch(c -> c.getNome().toLowerCase(Locale.ROOT).contains("fic")))
                .sorted(Comparator.comparingDouble(Livro::getPrecoVenda))
                .limit(3)
                .collect(Collectors.toList());
        }

        if (candidatos.isEmpty()) {
            candidatos = selecionarLivrosParaPerfil(perfil, catalogo, 2);
        }

        StringBuilder sb = new StringBuilder("Com certeza! Atendendo exatamente ao que você pediu, sugiro: ");
        for (int i = 0; i < Math.min(3, candidatos.size()); i++) {
            Livro l = candidatos.get(i);
            sb.append(l.getTitulo()).append(" (").append(l.getAutor().getNome()).append(", R$ ")
              .append(String.format(Locale.forLanguageTag("pt-BR"), "%.2f", l.getPrecoVenda()))
              .append(") — ").append(l.getSinopse());
            if (i < Math.min(3, candidatos.size()) - 1) sb.append(" ");
        }
        return sb.toString();
    }

    private List<Livro> filtrarPorCategoria(List<Livro> catalogo, String termoCat) {
        String t = termoCat.toLowerCase(Locale.ROOT);
        return catalogo.stream()
            .filter(l -> l.getCategorias().stream().anyMatch(c -> c.getNome().toLowerCase(Locale.ROOT).contains(t)))
            .limit(3)
            .collect(Collectors.toList());
    }

    private String criarLinhaChatML(String system, String user, String assistant) {
        JsonObject root = new JsonObject();
        JsonArray messages = new JsonArray();

        JsonObject mSys = new JsonObject();
        mSys.addProperty("role", "system");
        mSys.addProperty("content", system);
        messages.add(mSys);

        JsonObject mUsr = new JsonObject();
        mUsr.addProperty("role", "user");
        mUsr.addProperty("content", user);
        messages.add(mUsr);

        JsonObject mAst = new JsonObject();
        mAst.addProperty("role", "assistant");
        mAst.addProperty("content", assistant);
        messages.add(mAst);

        root.add("messages", messages);
        return gson.toJson(root);
    }
}
