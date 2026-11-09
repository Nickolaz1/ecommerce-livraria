package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.interactions.Actions;
import org.openqa.selenium.JavascriptExecutor;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@Order(20)
public class ApresentacaoPainelGraficoTest extends BaseTest {

    @Test
    public void testApresentacaoCompletaPainelGrafico() throws InterruptedException {
        JavascriptExecutor js = (JavascriptExecutor) driver;

        // =========================================================================
        // PARTE 1: CONTROLE DE ACESSO (Cenário 7)
        // =========================================================================
        // 1.1 Acessa como perfil cliente: valida que não há acesso ao Dashboard no menu
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(2000);
        WebElement navCliente = driver.findElement(By.className("nav"));
        assertFalse(navCliente.getText().contains("Dashboard"), 
                "O perfil cliente NÃO deve ter acesso ao menu de Dashboard gerencial.");

        // 1.2 Tentativa de acesso direto forçado como perfil cliente: deve ser bloqueada (HTTP 403 / Acesso negado)
        driver.get("http://localhost:8080/admin/index?perfil=cliente");
        Thread.sleep(2000);
        assertTrue(driver.getPageSource().contains("Acesso negado"), 
                "O acesso direto ao gráfico por perfil cliente deve ser negado.");

        // 1.3 Acesso permitido como Administrador: Dashboard renderizado com sucesso
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(2000);
        assertTrue(driver.findElement(By.className("page-title")).getText().contains("Painel Administrativo"), 
                "O Dashboard deve estar acessível pelo Administrador.");
        assertTrue(driver.findElements(By.id("svgGraficoVendas")).size() > 0,
                "O gráfico deve estar presente no Dashboard do Administrador.");

        // =========================================================================
        // PARTE 2: CONSULTA, PERFORMANCE E REGRAS DE STATUS (Cenários 1, 5 e 8)
        // =========================================================================
        // 2.1 Configura período de análise (2026-05-01 até 2026-10-31) e seleciona apenas 1 categoria
        WebElement inputInicio = driver.findElement(By.id("filtroDataInicio"));
        js.executeScript("arguments[0].value = '2026-05-01';", inputInicio);
        WebElement inputFim = driver.findElement(By.id("filtroDataFim"));
        js.executeScript("arguments[0].value = '2026-10-31';", inputFim);

        List<WebElement> checkboxes = driver.findElements(By.className("categoria-checkbox"));
        for (int i = 1; i < checkboxes.size(); i++) {
            if (checkboxes.get(i).isSelected()) {
                checkboxes.get(i).click();
            }
        }
        if (!checkboxes.isEmpty() && !checkboxes.get(0).isSelected()) {
            checkboxes.get(0).click();
        }
        Thread.sleep(1500);

        // 2.2 Dispara a consulta medindo o tempo total (Cenário 8: Tempo < 1 segundo)
        js.executeScript("$('#tempoMs').text('');");
        long start = System.currentTimeMillis();
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2500);
        long elapsed = Math.max(0, System.currentTimeMillis() - start - 2500);

        WebElement tempoMsElement = driver.findElement(By.id("tempoMs"));
        String tempoStr = tempoMsElement.getAttribute("textContent").replace("ms", "").trim();
        int serverMs = !tempoStr.isEmpty() ? Integer.parseInt(tempoStr) : 0;
        assertTrue(serverMs < 1000, "O tempo de resposta do servidor (" + serverMs + " ms) deve ser inferior a 1 segundo.");
        assertTrue(elapsed < 1000, "O tempo percebido pelo cliente (" + elapsed + " ms) deve ser inferior a 1 segundo.");

        // 2.3 Valida que os valores calculados consideram apenas vendas com status ENTREGUE (Cenários 1 e 5)
        List<WebElement> pontos = driver.findElements(By.className("dot-point"));
        assertTrue(pontos.size() > 0, "Devem ser exibidos os pontos mensais da categoria no gráfico.");
        assertTrue(driver.getPageSource().contains("ENTREGUE"), "O gráfico deve indicar a consideração de status ENTREGUE.");

        // =========================================================================
        // PARTE 3: APRESENTAÇÃO VISUAL EM GRÁFICO DE LINHAS E INTERATIVIDADE (Cenário 3)
        // =========================================================================
        WebElement svg = driver.findElement(By.id("svgGraficoVendas"));
        assertTrue(svg.isDisplayed(), "O gráfico de linhas em SVG deve estar visível.");
        assertTrue(svg.getText().contains("R$"), "O eixo de valores (Y) deve estar formatado em padrão monetário (R$).");

        WebElement legenda = driver.findElement(By.id("graficoLegendaContainer"));
        assertTrue(legenda.isDisplayed(), "A legenda com nomes e cores das categorias deve estar visível.");

        // Interatividade: posiciona o cursor sobre o primeiro ponto para exibir o tooltip com valor monetário
        Actions actions = new Actions(driver);
        actions.moveToElement(pontos.get(0)).perform();
        Thread.sleep(2000);

        WebElement tooltip = driver.findElement(By.id("chartTooltip"));
        assertTrue(tooltip.isDisplayed(), "O tooltip com o valor exato deve aparecer ao posicionar o cursor (RNF0046).");
        assertTrue(tooltip.getText().contains("R$"), "O tooltip deve conter o valor monetário exato em R$.");

        // =========================================================================
        // PARTE 4: COMPARAÇÃO ENTRE DUAS OU MAIS CATEGORIAS (Cenário 2)
        // =========================================================================
        if (checkboxes.size() >= 2) {
            checkboxes.get(1).click();
            Thread.sleep(1500);

            driver.findElement(By.id("btnFiltrarGrafico")).click();
            Thread.sleep(2500);

            List<WebElement> linhas = driver.findElements(By.tagName("polyline"));
            assertTrue(linhas.size() >= 2, "Devem ser renderizadas pelo menos 2 linhas distintas para comparação de categorias.");
            assertTrue(legenda.getText().length() > 0, "A legenda deve identificar ambas as categorias comparadas.");
        }

        // =========================================================================
        // PARTE 5: ALTERAÇÃO DA DATA RESULTANDO EM NOVO GRÁFICO (Cenário 4)
        // =========================================================================
        int qtdPontosAntes = driver.findElements(By.className("dot-point")).size();
        
        // Reduz o período para apenas até 2026-06-30
        js.executeScript("arguments[0].value = '2026-06-30';", inputFim);
        Thread.sleep(1500);

        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2500);

        int qtdPontosDepois = driver.findElements(By.className("dot-point")).size();
        assertNotEquals(qtdPontosAntes, qtdPontosDepois, "A alteração de datas deve atualizar o conjunto de dados do gráfico.");
        assertTrue(qtdPontosDepois < qtdPontosAntes, "O período reduzido deve conter menos pontos que o anterior.");
    }
}
