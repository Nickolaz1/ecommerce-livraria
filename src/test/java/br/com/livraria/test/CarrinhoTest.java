package br.com.livraria.test;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Order;
import org.openqa.selenium.By;
import org.openqa.selenium.Keys;
import org.openqa.selenium.WebElement;
import java.util.List;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertEquals;

@Order(1)
public class CarrinhoTest extends BaseTest {

    @Test
    public void testAdicionarMultiplosLivrosEAlterarQuantidade() throws InterruptedException {
        // 1. Acessa o catálogo
        driver.get("http://localhost:8080/cliente/catalogo");
        Thread.sleep(4000); // Pausa visual longa

        // Encontra todos os botões "Adicionar" dos livros no catálogo
        List<WebElement> botoesAdicionar = driver.findElements(By.className("add-link"));
        assertTrue(botoesAdicionar.size() >= 2, "O catálogo deve ter pelo menos 2 livros para este teste.");

        // 2. Adiciona o primeiro livro (índice 0)
        // O botão faz uma chamada AJAX em background e não recarrega a página.
        botoesAdicionar.get(0).click();
        Thread.sleep(4000); // Pausa visual para vermos a mensagem "Adicionado!"
        
        // 3. Adiciona o segundo livro (índice 1) da mesma página
        botoesAdicionar.get(1).click();
        Thread.sleep(4000); // Pausa visual
        
        // 4. Agora sim, clica no ícone do carrinho no cabeçalho para ir para a tela de carrinho
        driver.findElement(By.className("cart-link")).click();
        Thread.sleep(4000); // Pausa visual para ver a tela do carrinho carregando
        
        // Verifica se existem 2 itens no carrinho (inputs de quantidade)
        List<WebElement> inputsQuantidade = driver.findElements(By.name("quantidade"));
        assertEquals(2, inputsQuantidade.size(), "O carrinho deve ter 2 itens diferentes.");
        
        // 5. Altera a quantidade do primeiro item
        WebElement primeiroInput = inputsQuantidade.get(0);
        // O Selenium as vezes tem problemas com clear() em inputs numéricos disparando eventos muito rápido.
        // É mais seguro selecionar tudo (Ctrl+A / Cmd+A) e sobrescrever.
        primeiroInput.sendKeys(Keys.chord(Keys.CONTROL, "a"), "3", Keys.ENTER);
        
        Thread.sleep(5000); // Pausa visual BEM LONGA para vermos o total sendo atualizado (AJAX)
        
        // Verifica se o valor foi mantido
        inputsQuantidade = driver.findElements(By.name("quantidade"));
        assertEquals("3", inputsQuantidade.get(0).getAttribute("value"), "A quantidade do primeiro item deveria ter sido atualizada para 3.");
    }
}
