package br.com.livraria.dominio;

import java.util.Date;

public class BloqueioEstoque extends EntidadeDominio {
    private String sessionId;
    private Integer livroId;
    private Integer quantidade;
    private Date dataBloqueio;

    public BloqueioEstoque() {}

    public BloqueioEstoque(String sessionId, Integer livroId, Integer quantidade) {
        this.sessionId = sessionId;
        this.livroId = livroId;
        this.quantidade = quantidade;
        this.dataBloqueio = new Date();
    }

    public String getSessionId() { return sessionId; }
    public void setSessionId(String sessionId) { this.sessionId = sessionId; }

    public Integer getLivroId() { return livroId; }
    public void setLivroId(Integer livroId) { this.livroId = livroId; }

    public Integer getQuantidade() { return quantidade; }
    public void setQuantidade(Integer quantidade) { this.quantidade = quantidade; }

    public Date getDataBloqueio() { return dataBloqueio; }
    public void setDataBloqueio(Date dataBloqueio) { this.dataBloqueio = dataBloqueio; }
}
