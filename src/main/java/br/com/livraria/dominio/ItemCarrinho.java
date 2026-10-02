package br.com.livraria.dominio;

public class ItemCarrinho {
    private Livro livro;
    private Integer quantidade;

    public ItemCarrinho() {}

    public ItemCarrinho(Livro livro, Integer quantidade) {
        this.livro = livro;
        this.quantidade = quantidade;
    }

    public Livro getLivro() { return livro; }
    public void setLivro(Livro livro) { this.livro = livro; }

    public Integer getQuantidade() { return quantidade; }
    public void setQuantidade(Integer quantidade) { this.quantidade = quantidade; }

    public Double getSubtotal() {
        if (livro != null && livro.getPrecoVenda() != null && quantidade != null) {
            return livro.getPrecoVenda() * quantidade;
        }
        return 0.0;
    }
}