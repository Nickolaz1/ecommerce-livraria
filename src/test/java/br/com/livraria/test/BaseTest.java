package br.com.livraria.test;

import io.github.bonigarcia.wdm.WebDriverManager;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import java.time.Duration;

public class BaseTest {

    protected WebDriver driver;

    @BeforeAll
    public static void setupClass() {
        // Baixa e configura o chromedriver correspondente a sua versão do Chrome
        WebDriverManager.chromedriver().setup();
    }

    @BeforeEach
    public void setupTest() {
        ChromeOptions options = new ChromeOptions();
        // Ajusta o zoom da tela para 80% para melhorar a visualização na apresentação
        options.addArguments("--force-device-scale-factor=0.8");
        // Se quiséssemos rodar no Docker sem interface visual, descomentaríamos a linha abaixo:
        // options.addArguments("--headless"); 
        
        driver = new ChromeDriver(options);
        driver.manage().window().maximize();
        // Espera implícita para dar tempo dos elementos aparecerem na tela
        driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
    }

    @AfterEach
    public void teardown() {
        // Fecha o navegador após cada teste
        if (driver != null) {
            driver.quit();
        }
    }
}
