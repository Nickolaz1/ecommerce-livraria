package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.interactions.Actions;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(14)
public class ApresentacaoGraficoLinhasMensalTest extends BaseTest {

    @Test
    public void testApresentacaoVisualGraficoLinhasEInteratividade() throws InterruptedException {
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        // 1. Valida existência do container e do SVG (RNF0043)
        WebElement svg = driver.findElement(By.id("svgGraficoVendas"));
        assertTrue(svg.isDisplayed(), "O gráfico de linhas em SVG deve estar visível.");

        // 2. Valida formatação monetária no eixo Y (RNF0044)
        String svgText = svg.getText();
        assertTrue(svgText.contains("R$"), "O eixo de valores deve exibir a formatação monetária em Reais (R$).");

        // 3. Valida legenda inferior identificando cores e nomes (RNF0045)
        WebElement legenda = driver.findElement(By.id("graficoLegendaContainer"));
        assertTrue(legenda.isDisplayed(), "A legenda inferior deve estar visível.");

        // 4. Valida interatividade (tooltip ao posicionar o cursor sobre ponto - RNF0046)
        List<WebElement> pontos = driver.findElements(By.className("dot-point"));
        assertTrue(pontos.size() > 0, "Devem existir pontos interativos no gráfico.");

        Actions actions = new Actions(driver);
        actions.moveToElement(pontos.get(0)).perform();
        Thread.sleep(1500);

        WebElement tooltip = driver.findElement(By.id("chartTooltip"));
        assertTrue(tooltip.isDisplayed(), "O tooltip com o valor exato deve aparecer ao posicionar o cursor (RNF0046).");
        assertTrue(tooltip.getText().contains("R$"), "O tooltip deve conter o valor monetário exato.");
    }
}
