package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class Carrinho {
    private List<ItemCarrinho> itens;

    public Carrinho() {
        this.itens = new ArrayList<>();
    }

    public List<ItemCarrinho> getItens() {
        return itens;
    }

    public void adicionarItem(Livro livro, Integer quantidade) {
        Optional<ItemCarrinho> existente = itens.stream()
                .filter(i -> i.getLivro().getId().equals(livro.getId()))
                .findFirst();

        if (existente.isPresent()) {
            ItemCarrinho item = existente.get();
            // RN0031: Validar se a quantidade total nao excede o estoque
            int novaQuantidade = item.getQuantidade() + quantidade;
            if (novaQuantidade <= livro.getQuantidadeEmEstoque()) {
                item.setQuantidade(novaQuantidade);
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível.");
            }
        } else {
            if (quantidade <= livro.getQuantidadeEmEstoque()) {
                itens.add(new ItemCarrinho(livro, quantidade));
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível.");
            }
        }
    }

        public void atualizarItem(Integer livroId, Integer novaQuantidade) {
        itens.stream().filter(i -> i.getLivro().getId().equals(livroId)).findFirst().ifPresent(item -> {
            if (novaQuantidade <= item.getLivro().getQuantidadeEmEstoque()) {
                item.setQuantidade(novaQuantidade);
            } else {
                throw new IllegalArgumentException("A quantidade excede o estoque disponível.");
            }
        });
    }

    public void removerItem(Integer livroId) {
        itens.removeIf(i -> i.getLivro().getId().equals(livroId));
    }

        private Double frete = 0.0;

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