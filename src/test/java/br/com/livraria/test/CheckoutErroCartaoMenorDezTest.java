package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.WebElement;
import static org.junit.jupiter.api.Assertions.assertTrue;
import java.util.List;

@Order(5)
public class CheckoutErroCartaoMenorDezTest extends BaseTest {

    @Test
    public void testErroCartaoComValorInferiorDez() throws InterruptedException {
        // 1. Acessa o catálogo e adiciona um livro
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000);

        driver.findElements(By.className("add-link")).get(0).click();
        Thread.sleep(4000);
        
        // Vai para o carrinho
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000);
        
        // Vai para o checkout
        driver.findElement(By.linkText("Ir para o Pagamento")).click();
        Thread.sleep(4000);
        
        // 2. Prepara os campos dos cartões
        List<WebElement> inputsValorCartao = driver.findElements(By.xpath("//input[starts-with(@name, 'valorCartao_')]"));
        List<WebElement> botoesMax = driver.findElements(By.xpath("//button[text()='Máx']"));
        assertTrue(inputsValorCartao.size() >= 2, "O cliente precisa ter pelo menos 2 cartões cadastrados.");
        
        // Preenche APENAS R$ 5,00 no primeiro cartão (isso deve violar a regra de negócio)
        inputsValorCartao.get(0).sendKeys("5");
        Thread.sleep(4000); // Pausa visual
        
        // Preenche o restante no segundo cartão usando o botão "Máx"
        botoesMax.get(1).click();
        Thread.sleep(4000); // Pausa visual
        
        // 3. Tenta confirmar o pagamento
        driver.findElement(By.id("btnConfirmarCompra")).click();
        Thread.sleep(3000); // Aguarda o alert aparecer
        
        // 4. Captura e valida a mensagem de bloqueio
        org.openqa.selenium.Alert alert = driver.switchTo().alert();
        String alertText = alert.getText();
        
        // Valida se o sistema disparou a regra RN0034 informando o erro
        assertTrue(alertText.contains("valor mínimo para pagamento em cartão de crédito é R$ 10,00"), 
            "Deveria exibir o alerta de limite mínimo de 10 reais.");
            
        alert.accept(); // Fecha o alerta
        Thread.sleep(3000);
        
        // 5. Garante que a compra NÃO foi concluída e o cliente ainda está na tela de Checkout
        String currentUrl = driver.getCurrentUrl();
        assertTrue(currentUrl.contains("/cliente/checkout"), "O sistema deveria bloquear a compra e manter o cliente na tela de checkout.");
    }
}
