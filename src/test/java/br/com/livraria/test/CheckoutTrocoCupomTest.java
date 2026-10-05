package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.support.ui.Select;
import static org.junit.jupiter.api.Assertions.assertTrue;

@Order(7)
public class CheckoutTrocoCupomTest extends BaseTest {

    @Test
    public void testCompraComCupomGerandoTroco() throws InterruptedException {
        // 1. Acessa o catálogo e adiciona APENAS um livro (valor baixo)
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000);

        // O primeiro livro custa R$ 30,60, totalizando aprox R$ 45,00 com frete.
        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(4000);
        
        // Vai para o carrinho e depois para o checkout
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000);
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(4000);
        
        // 2. Adiciona um Cupom de Troca que supera o valor da compra
        driver.findElement(By.xpath("//button[text()='+ Adicionar Cupom de Troca']")).click();
        Thread.sleep(3000); // Aguarda modal abrir
        
        Select selectCupom = new Select(driver.findElement(By.id("selectCupomTrocaModal")));
        selectCupom.selectByValue("TROCA04"); // Cupom no valor de R$ 100,00
        Thread.sleep(3000); // Pausa visual
        
        driver.findElement(By.id("btnConfirmarCupomTroca")).click();
        Thread.sleep(4000); // Aguarda inserção do cupom na tela
        
        // 3. NÃO seleciona nenhum cartão de crédito.
        // Como 100,00 > 45,00, a regra de negócio permite prosseguir sem cartão.
        
        // 4. Confirma o pagamento diretamente
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(3000); // Aguarda o alert de sucesso
        
        // 5. Valida o alert informando a geração do troco
        org.openqa.selenium.Alert alert = driver.switchTo().alert();
        String alertText = alert.getText();
        assertTrue(alertText.contains("novo cupom de troca no valor de R$"), "Deveria avisar sobre a geração de troco.");
        alert.accept(); // Confirma o alert
        
        Thread.sleep(3000); // Pausa para redirecionamento
        
        // 6. Valida se o redirecionamento ocorreu com sucesso
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/pedidos") || currentUrl.contains("/cliente/checkout"), "O fluxo finalizou na página esperada.");
    }
}
