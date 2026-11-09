package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(19)
public class TempoRespostaConsultaInferiorUmSegundoTest extends BaseTest {

    @Test
    public void testTempoDeRespostaInferiorAUmSegundo() throws InterruptedException {
        driver.get("http://localhost:8080/admin/index");
        Thread.sleep(3000);

        // 1. Dispara a consulta medindo o tempo total da requisição
        long start = System.currentTimeMillis();
        driver.findElement(By.id("btnFiltrarGrafico")).click();
        Thread.sleep(2000);
        long elapsed = System.currentTimeMillis() - start - 2000;

        // 2. Lê o tempo medido internamente pelo servidor (armazenado no elemento oculto #tempoMs)
        WebElement tempoMsElement = driver.findElement(By.id("tempoMs"));
        String tempoStr = tempoMsElement.getAttribute("textContent").replace("ms", "").trim();
        int serverMs = Integer.parseInt(tempoStr);

        // 3. Valida conformidade com o RNF0011 (resposta em no máximo 1 segundo = 1000ms)
        assertTrue(serverMs < 1000, "O tempo de resposta do servidor (" + serverMs + " ms) deve ser inferior a 1 segundo.");
        assertTrue(elapsed < 1000, "O tempo total percebido pelo cliente (" + elapsed + " ms) deve ser inferior a 1 segundo.");
    }
}
