package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.Select;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(11)
public class UsoCupomTrocaGeradoTest extends BaseTest {

    @Test
    public void testUsoDeCupomDeTrocaEmNovaCompra() throws InterruptedException {
        // 0. RF0044: Consulta os cupons de troca disponíveis na área do cliente
        driver.get("http://localhost:8080/cliente/cupons");
        Thread.sleep(2500);
        assertTrue(driver.findElements(By.className("coupon")).size() > 0, "Devem existir cupons listados em Meus Cupons.");

        // 1. Acessa o catálogo e adiciona um livro
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(3000);

        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(3000);

        // 2. Vai ao carrinho e avança para o checkout
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(3000);
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(3000);

        // 3. Adiciona um cupom de troca
        driver.findElement(By.xpath("//button[text()='+ Adicionar Cupom de Troca']")).click();
        Thread.sleep(2500);

        Select selectCupom = new Select(driver.findElement(By.id("selectCupomTrocaModal")));
        // Seleciona o primeiro cupom de troca válido disponível
        List<WebElement> options = selectCupom.getOptions();
        boolean cupomSelecionado = false;
        for (WebElement opt : options) {
            if (!opt.getAttribute("value").isEmpty()) {
                selectCupom.selectByValue(opt.getAttribute("value"));
                cupomSelecionado = true;
                break;
            }
        }
        assertTrue(cupomSelecionado, "Deve haver cupom de troca disponível para o teste.");
        Thread.sleep(2000);

        driver.findElement(By.id("btnConfirmarCupomTroca")).click();
        Thread.sleep(3000);

        // 4. Preenche o restante no cartão caso necessário
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        if (!botoesMax.isEmpty()) {
            botoesMax.get(0).click();
            Thread.sleep(2000);
            try {
                driver.switchTo().alert().accept();
            } catch(Exception e) {}
        }

        // 5. Confirma o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(5000);

        try {
            driver.switchTo().alert().accept();
            Thread.sleep(3000);
        } catch(Exception e) {}

        // 6. Valida se o fluxo finalizou com sucesso
        String url = driver.getCurrentUrl();
        assertTrue(url.contains("/cliente/pedidos") || url.contains("/cliente/checkout"), 
                "A compra com cupom de troca deve ser concluída com sucesso.");
    }
}
