package br.com.livraria.dominio;

import java.math.BigDecimal;

public class ItemTroca extends EntidadeDominio {
    private Integer trocaId;
    private Integer itemPedidoId;
    private Livro livro;
    private Integer quantidade;
    private BigDecimal precoUnitario;

    public Integer getTrocaId() { return trocaId; }
    public void setTrocaId(Integer trocaId) { this.trocaId = trocaId; }

    public Integer getItemPedidoId() { return itemPedidoId; }
    public void setItemPedidoId(Integer itemPedidoId) { this.itemPedidoId = itemPedidoId; }

    public Livro getLivro() { return livro; }
    public void setLivro(Livro livro) { this.livro = livro; }

    public Integer getQuantidade() { return quantidade; }
    public void setQuantidade(Integer quantidade) { this.quantidade = quantidade; }

    public BigDecimal getPrecoUnitario() { return precoUnitario; }
    public void setPrecoUnitario(BigDecimal precoUnitario) { this.precoUnitario = precoUnitario; }

    public BigDecimal getSubtotal() {
        if (precoUnitario != null && quantidade != null) {
            return precoUnitario.multiply(BigDecimal.valueOf(quantidade));
        }
        return BigDecimal.ZERO;
    }
}
