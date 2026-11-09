package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(6)
public class ExpiracaoBloqueioCarrinhoTest extends BaseTest {

    @Test
    public void testExpiracaoBloqueioCarrinhoEReadicao() throws InterruptedException {
        // 1. Acessa catálogo e adiciona um livro
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(2500);

        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(2500);

        // 2. Vai para o carrinho
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(2500);

        // Verifica que o botão de pagamento está ativo
        assertTrue(driver.findElements(By.linkText("Ir para o Pagamento")).size() > 0, 
                "O botão 'Ir para o Pagamento' deve estar ativo com itens no carrinho.");

        // 3. Simula a expiração do bloqueio temporário (RN0044 / RNF0042)
        driver.findElement(By.id("btnSimularExpiracao")).click();
        Thread.sleep(3000);

        // 4. Valida se a mensagem de alerta de itens expirados foi exibida (RNF0042)
        WebElement alerta = driver.findElement(By.id("alertaExpiracaoBloqueio"));
        assertTrue(alerta.isDisplayed(), "Deveria exibir o alerta de expiração do bloqueio de itens.");
        assertTrue(alerta.getText().contains("Itens removidos por expiração"), "O texto deve alertar sobre a remoção por prazo.");

        // 5. Valida que a opção de comprar foi desabilitada (RNF0042)
        assertTrue(driver.findElements(By.id("btnPagamentoDesabilitado")).size() > 0, 
                "A opção de compra deve estar desabilitada após expiração.");

        // 6. Clica no botão para readicionar o item ao carrinho
        WebElement btnReadicionar = driver.findElement(By.xpath("//button[contains(text(), '+ Readicionar ao Carrinho')]"));
        assertTrue(btnReadicionar.isDisplayed(), "Deve haver botão para readicionar o item expirado.");
        btnReadicionar.click();
        Thread.sleep(3000);

        // 7. Valida que o item retornou ao carrinho e o botão 'Ir para o Pagamento' voltou a ficar habilitado
        assertTrue(driver.findElements(By.linkText("Ir para o Pagamento")).size() > 0, 
                "Após readicionar o item, a opção de compra deve estar novamente habilitada.");
    }
}
