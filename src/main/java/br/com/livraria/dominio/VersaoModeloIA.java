package br.com.livraria.dominio;

import java.math.BigDecimal;
import java.util.Date;

public class VersaoModeloIA extends EntidadeDominio {
    private String versao;
    private String modeloBase;
    private String nomeModeloOllama;
    private Integer totalExemplosTreino;
    private Integer qtdVendasUsadas;
    private Integer qtdFeedbacksUsados;
    private BigDecimal lossInicial;
    private BigDecimal lossFinal;
    private String observacoes;
    private Boolean ativo = true;
    private Date dataTreinamento;

    public String getVersao() { return versao; }
    public void setVersao(String versao) { this.versao = versao; }

    public String getModeloBase() { return modeloBase; }
    public void setModeloBase(String modeloBase) { this.modeloBase = modeloBase; }

    public String getNomeModeloOllama() { return nomeModeloOllama; }
    public void setNomeModeloOllama(String nomeModeloOllama) { this.nomeModeloOllama = nomeModeloOllama; }

    public Integer getTotalExemplosTreino() { return totalExemplosTreino; }
    public void setTotalExemplosTreino(Integer totalExemplosTreino) { this.totalExemplosTreino = totalExemplosTreino; }

    public Integer getQtdVendasUsadas() { return qtdVendasUsadas; }
    public void setQtdVendasUsadas(Integer qtdVendasUsadas) { this.qtdVendasUsadas = qtdVendasUsadas; }

    public Integer getQtdFeedbacksUsados() { return qtdFeedbacksUsados; }
    public void setQtdFeedbacksUsados(Integer qtdFeedbacksUsados) { this.qtdFeedbacksUsados = qtdFeedbacksUsados; }

    public BigDecimal getLossInicial() { return lossInicial; }
    public void setLossInicial(BigDecimal lossInicial) { this.lossInicial = lossInicial; }

    public BigDecimal getLossFinal() { return lossFinal; }
    public void setLossFinal(BigDecimal lossFinal) { this.lossFinal = lossFinal; }

    public String getObservacoes() { return observacoes; }
    public void setObservacoes(String observacoes) { this.observacoes = observacoes; }

    public Boolean getAtivo() { return ativo; }
    public void setAtivo(Boolean ativo) { this.ativo = ativo; }

    public Date getDataTreinamento() { return dataTreinamento; }
    public void setDataTreinamento(Date dataTreinamento) { this.dataTreinamento = dataTreinamento; }
}
