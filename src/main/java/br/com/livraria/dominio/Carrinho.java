package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class Carrinho {
    private List<ItemCarrinho> itens = new ArrayList<>();
    private List<ItemCarrinho> itensExpirados = new ArrayList<>();
    private Double frete = 0.0;
    private Long ultimoBloqueioMillis = null;
    private int tempoLimiteSegundos = 600; // 10 minutos padrão
    private boolean expirado = false;

    public Carrinho() {}

    public List<ItemCarrinho> getItens() {
        return itens;
    }

    public List<ItemCarrinho> getItensExpirados() {
        return itensExpirados;
    }

    public boolean isExpirado() {
        return expirado;
    }

    public void setExpirado(boolean expirado) {
        this.expirado = expirado;
    }

    public int getTempoLimiteSegundos() {
        return tempoLimiteSegundos;
    }

    public void setTempoLimiteSegundos(int tempoLimiteSegundos) {
        this.tempoLimiteSegundos = tempoLimiteSegundos;
    }

    public Long getUltimoBloqueioMillis() {
        return ultimoBloqueioMillis;
    }

    public void renovarTimestampBloqueio() {
        this.ultimoBloqueioMillis = System.currentTimeMillis();
        this.expirado = false;
        this.tempoLimiteSegundos = 600;
    }

    public long getTempoRestanteSegundos() {
        if (ultimoBloqueioMillis == null || itens.isEmpty()) return 0;
        long decorridoSegundos = (System.currentTimeMillis() - ultimoBloqueioMillis) / 1000L;
        return Math.max(0, tempoLimiteSegundos - decorridoSegundos);
    }

    public boolean verificarEProcessarExpiracao() {
        if (itens.isEmpty() || ultimoBloqueioMillis == null) {
            return false;
        }
        if (getTempoRestanteSegundos() <= 0) {
            // RNF0042: O prazo expirou! Mover itens para itensExpirados
            itensExpirados.clear();
            itensExpirados.addAll(itens);
            itens.clear();
            expirado = true;
            return true;
        }
        return false;
    }

    public void adicionarItem(Livro livro, Integer quantidade) {
        if (livro == null || quantidade == null || quantidade <= 0) {
            throw new IllegalArgumentException("Dados inválidos para adicionar ao carrinho.");
        }

        // Se havia expirado e está readicionando, remove de itensExpirados
        itensExpirados.removeIf(i -> i.getLivro().getId().equals(livro.getId()));

        Optional<ItemCarrinho> existente = itens.stream()
                .filter(i -> i.getLivro().getId().equals(livro.getId()))
                .findFirst();

        if (existente.isPresent()) {
            ItemCarrinho item = existente.get();
            int novaQuantidade = item.getQuantidade() + quantidade;
            if (novaQuantidade <= livro.getQuantidadeEmEstoque()) {
                item.setQuantidade(novaQuantidade);
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível (" + livro.getQuantidadeEmEstoque() + " unidades).");
            }
        } else {
            if (quantidade <= livro.getQuantidadeEmEstoque()) {
                itens.add(new ItemCarrinho(livro, quantidade));
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível (" + livro.getQuantidadeEmEstoque() + " unidades).");
            }
        }
        renovarTimestampBloqueio();
    }

    public void atualizarItem(Integer livroId, Integer novaQuantidade) {
        itens.stream().filter(i -> i.getLivro().getId().equals(livroId)).findFirst().ifPresent(item -> {
            if (novaQuantidade <= item.getLivro().getQuantidadeEmEstoque()) {
                item.setQuantidade(novaQuantidade);
                renovarTimestampBloqueio();
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível (" + item.getLivro().getQuantidadeEmEstoque() + " unidades).");
            }
        });
    }

    public void removerItem(Integer livroId) {
        itens.removeIf(i -> i.getLivro().getId().equals(livroId));
        itensExpirados.removeIf(i -> i.getLivro().getId().equals(livroId));
        if (itens.isEmpty()) {
            ultimoBloqueioMillis = null;
        } else {
            renovarTimestampBloqueio();
        }
    }

    public void readicionarItem(Integer livroId, Livro livroDisponivel) {
        ItemCarrinho itemExpirado = itensExpirados.stream()
                .filter(i -> i.getLivro().getId().equals(livroId))
                .findFirst().orElse(null);

        if (itemExpirado != null) {
            itensExpirados.remove(itemExpirado);
            int qtde = Math.min(itemExpirado.getQuantidade(), livroDisponivel.getQuantidadeEmEstoque());
            if (qtde > 0) {
                adicionarItem(livroDisponivel, qtde);
            }
        }
    }

    public Double getFrete() {
        return frete;
    }

    public void setFrete(Double frete) {
        this.frete = frete;
    }

    public Double getSubtotal() {
        return itens.stream().mapToDouble(ItemCarrinho::getSubtotal).sum();
    }

    public Double getTotal() {
        return getSubtotal() + (frete != null ? frete : 0.0);
    }
}
