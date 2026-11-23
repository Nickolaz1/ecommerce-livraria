package br.com.livraria.dominio;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class ChatMensagem extends EntidadeDominio {
    private Integer conversaId;
    private String remetente; // USER ou ASSISTANT
    private String conteudo;
    private String livrosRecomendadosIds;
    private String modeloVersao;
    private Date dataEnvio;
    private ChatFeedback feedback;
    private List<Livro> livrosRecomendados = new ArrayList<>();

    public Integer getConversaId() { return conversaId; }
    public void setConversaId(Integer conversaId) { this.conversaId = conversaId; }

    public String getRemetente() { return remetente; }
    public void setRemetente(String remetente) { this.remetente = remetente; }

    public String getConteudo() { return conteudo; }
    public void setConteudo(String conteudo) { this.conteudo = conteudo; }

    public String getLivrosRecomendadosIds() { return livrosRecomendadosIds; }
    public void setLivrosRecomendadosIds(String livrosRecomendadosIds) { this.livrosRecomendadosIds = livrosRecomendadosIds; }

    public String getModeloVersao() { return modeloVersao; }
    public void setModeloVersao(String modeloVersao) { this.modeloVersao = modeloVersao; }

    public Date getDataEnvio() { return dataEnvio; }
    public void setDataEnvio(Date dataEnvio) { this.dataEnvio = dataEnvio; }

    public ChatFeedback getFeedback() { return feedback; }
    public void setFeedback(ChatFeedback feedback) { this.feedback = feedback; }

    public List<Livro> getLivrosRecomendados() { return livrosRecomendados; }
    public void setLivrosRecomendados(List<Livro> livrosRecomendados) { this.livrosRecomendados = livrosRecomendados; }
}
