package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(15)
public class AlteracaoPeriodoAtualizaGraficoTest extends BaseTest {

    @Test
    public void testAlteracaoDeDatasAtualizaGrafico() throws InterruptedException {
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        // Conta a quantidade de pontos com o período padrão anual completo
        List<WebElement> pontosIniciais = driver.findElements(By.className("dot-point"));
        int qtdInicial = pontosIniciais.size();
        assertTrue(qtdInicial > 0, "Deve haver pontos no período padrão completo.");

        // 1. Altera a data de fim para reduzir o intervalo (apenas até Junho/2026)
        org.openqa.selenium.JavascriptExecutor js = (org.openqa.selenium.JavascriptExecutor) driver;
        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-06-30';", inputFim);
        Thread.sleep(1500);

        // 2. Clica em Filtrar
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(3000);

        // 3. Valida que a quantidade de pontos do gráfico mudou refletindo o novo filtro
        List<WebElement> pontosFiltrados = driver.findElements(By.className("dot-point"));
        int qtdFiltrada = pontosFiltrados.size();
        
        assertNotEquals(qtdInicial, qtdFiltrada, "A alteração de período deve resultar em um novo conjunto de dados no gráfico.");
        assertTrue(qtdFiltrada < qtdInicial, "O intervalo reduzido deve conter menos pontos que o intervalo anual completo.");
    }
}
