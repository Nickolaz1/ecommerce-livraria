package br.com.livraria.service;

import br.com.livraria.dao.ChatbotDAO;
import br.com.livraria.dao.ClienteDAO;
import br.com.livraria.dao.LivroDAO;
import br.com.livraria.dao.PedidoDAO;
import br.com.livraria.dao.PreferenciaClienteDAO;
import br.com.livraria.dominio.*;

import java.util.*;
import java.util.stream.Collectors;

public class PerfilLeitorService {

    private final ClienteDAO clienteDAO = new ClienteDAO();
    private final PreferenciaClienteDAO preferenciaDAO = new PreferenciaClienteDAO();
    private final PedidoDAO pedidoDAO = new PedidoDAO();
    private final LivroDAO livroDAO = new LivroDAO();
    private final ChatbotDAO chatbotDAO = new ChatbotDAO();

    public static class PerfilLeitor {
        private Cliente cliente;
        private PreferenciaCliente preferenciasExplicitas;
        private List<Livro> livrosJaComprados = new ArrayList<>();
        private Set<Integer> idsLivrosJaComprados = new HashSet<>();
        private List<String> categoriasCompradas = new ArrayList<>();
        private List<String> autoresComprados = new ArrayList<>();
        private List<String> categoriasConsolidadas = new ArrayList<>();
        private List<ChatFeedback> feedbacksRecentes = new ArrayList<>();
        private int totalPedidosEfetivados;

        public Cliente getCliente() { return cliente; }
        public PreferenciaCliente getPreferenciasExplicitas() { return preferenciasExplicitas; }
        public List<Livro> getLivrosJaComprados() { return livrosJaComprados; }
        public Set<Integer> getIdsLivrosJaComprados() { return idsLivrosJaComprados; }
        public List<String> getCategoriasCompradas() { return categoriasCompradas; }
        public List<String> getAutoresComprados() { return autoresComprados; }
        public List<String> getCategoriasConsolidadas() { return categoriasConsolidadas; }
        public List<ChatFeedback> getFeedbacksRecentes() { return feedbacksRecentes; }
        public int getTotalPedidosEfetivados() { return totalPedidosEfetivados; }

        public String resumirParaPrompt() {
            StringBuilder sb = new StringBuilder();
            sb.append("Cliente: ").append(cliente != null ? cliente.getNome() : "Cliente").append("\n");

            if (preferenciasExplicitas != null && !preferenciasExplicitas.getCategoriasFavoritas().isEmpty()) {
                String catsExp = preferenciasExplicitas.getCategoriasFavoritas().stream()
                    .map(Categoria::getNome).collect(Collectors.joining(", "));
                sb.append("Categorias favoritas declaradas: ").append(catsExp).append("\n");
            }
            if (preferenciasExplicitas != null && naoVazio(preferenciasExplicitas.getAutoresFavoritos())) {
                sb.append("Autores favoritos declarados: ").append(preferenciasExplicitas.getAutoresFavoritos()).append("\n");
            }
            if (preferenciasExplicitas != null && naoVazio(preferenciasExplicitas.getTemasInteresse())) {
                sb.append("Temas de interesse: ").append(preferenciasExplicitas.getTemasInteresse()).append("\n");
            }
            if (preferenciasExplicitas != null && naoVazio(preferenciasExplicitas.getEstiloLeitura())) {
                sb.append("Estilo de leitura: ").append(preferenciasExplicitas.getEstiloLeitura()).append("\n");
            }

            if (!livrosJaComprados.isEmpty()) {
                String titulos = livrosJaComprados.stream()
                    .map(Livro::getTitulo).collect(Collectors.joining("; "));
                sb.append("Livros já comprados pelo cliente (NÃO recomendar novamente como novidade): ").append(titulos).append("\n");
            } else {
                sb.append("Livros já comprados: nenhum pedido efetivado ainda.\n");
            }

            if (!categoriasCompradas.isEmpty()) {
                sb.append("Categorias mais compradas (histórico): ").append(String.join(", ", categoriasCompradas)).append("\n");
            }
            if (!autoresComprados.isEmpty()) {
                sb.append("Autores já lidos/comprados: ").append(String.join(", ", autoresComprados)).append("\n");
            }

            List<String> rejeicoes = feedbacksRecentes.stream()
                .filter(f -> "NAO_UTIL".equalsIgnoreCase(f.getAvaliacao()) && naoVazio(f.getComentario()))
                .limit(2)
                .map(ChatFeedback::getComentario)
                .collect(Collectors.toList());
            if (!rejeicoes.isEmpty()) {
                sb.append("Pontos a evitar (feedbacks negativos recentes): ").append(String.join(" | ", rejeicoes)).append("\n");
            }

            return sb.toString();
        }

        private boolean naoVazio(String s) {
            return s != null && !s.trim().isEmpty();
        }
    }

    public PerfilLeitor construirPerfil(int clienteId) {
        PerfilLeitor perfil = new PerfilLeitor();
        perfil.cliente = clienteDAO.consultarPorId(clienteId);
        perfil.preferenciasExplicitas = preferenciaDAO.consultarPorClienteId(clienteId);

        Map<Integer, Livro> mapaCatalogo = new HashMap<>();
        for (Livro l : livroDAO.consultarCatalogoCompleto()) {
            mapaCatalogo.put(l.getId(), l);
        }

        Pedido filtro = new Pedido();
        filtro.setClienteId(clienteId);
        List<EntidadeDominio> pedidosEnt = pedidoDAO.consultar(filtro);

        Map<String, Integer> freqCategorias = new LinkedHashMap<>();
        Map<String, Integer> freqAutores = new LinkedHashMap<>();
        Map<Integer, Livro> compradosMap = new LinkedHashMap<>();

        for (EntidadeDominio ed : pedidosEnt) {
            Pedido p = (Pedido) ed;
            String st = p.getStatus() != null ? p.getStatus().toUpperCase(Locale.ROOT) : "";
            if (!st.equals("APROVADA") && !st.equals("EM_TRANSPORTE") && !st.equals("ENTREGUE")) {
                continue;
            }
            perfil.totalPedidosEfetivados++;
            if (p.getItens() != null) {
                for (ItemPedido item : p.getItens()) {
                    if (item.getLivro() == null || item.getLivro().getId() == null) continue;
                    int livroId = item.getLivro().getId();
                    Livro livroCompleto = mapaCatalogo.getOrDefault(livroId, item.getLivro());
                    compradosMap.putIfAbsent(livroId, livroCompleto);
                    perfil.idsLivrosJaComprados.add(livroId);

                    int peso = item.getQuantidade() != null ? item.getQuantidade() : 1;
                    if (livroCompleto.getCategorias() != null) {
                        for (Categoria cat : livroCompleto.getCategorias()) {
                            freqCategorias.merge(cat.getNome(), peso, Integer::sum);
                        }
                    }
                    if (livroCompleto.getAutor() != null && livroCompleto.getAutor().getNome() != null) {
                        freqAutores.merge(livroCompleto.getAutor().getNome(), peso, Integer::sum);
                    }
                }
            }
        }

        perfil.livrosJaComprados = new ArrayList<>(compradosMap.values());
        perfil.categoriasCompradas = freqCategorias.entrySet().stream()
            .sorted((a, b) -> b.getValue().compareTo(a.getValue()))
            .map(Map.Entry::getKey)
            .collect(Collectors.toList());
        perfil.autoresComprados = freqAutores.entrySet().stream()
            .sorted((a, b) -> b.getValue().compareTo(a.getValue()))
            .map(Map.Entry::getKey)
            .collect(Collectors.toList());

        LinkedHashSet<String> consolidadas = new LinkedHashSet<>();
        if (perfil.preferenciasExplicitas != null && perfil.preferenciasExplicitas.getCategoriasFavoritas() != null) {
            for (Categoria c : perfil.preferenciasExplicitas.getCategoriasFavoritas()) {
                consolidadas.add(c.getNome());
            }
        }
        consolidadas.addAll(perfil.categoriasCompradas);
        perfil.categoriasConsolidadas = new ArrayList<>(consolidadas);

        perfil.feedbacksRecentes = chatbotDAO.listarFeedbacksPorCliente(clienteId, 6);
        return perfil;
    }
}
