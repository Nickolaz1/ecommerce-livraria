/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE TABLE IF NOT EXISTS `autores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bandeiras` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `categorias` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `clientes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `genero` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_nascimento` date NOT NULL,
  `cpf` varchar(14) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_telefone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ddd` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_telefone` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `senha` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ranking` int DEFAULT '0',
  `ativo` tinyint(1) DEFAULT '1',
  `data_cadastro` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cpf` (`cpf`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cartoes_credito` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `bandeira_id` int NOT NULL,
  `numero` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome_impresso` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `validade` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cvv` varchar(4) COLLATE utf8mb4_unicode_ci NOT NULL,
  `preferencial` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  KEY `bandeira_id` (`bandeira_id`),
  CONSTRAINT `cartoes_credito_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cartoes_credito_ibfk_2` FOREIGN KEY (`bandeira_id`) REFERENCES `bandeiras` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cupons` (
  `id` int NOT NULL AUTO_INCREMENT,
  `codigo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_desconto` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` decimal(10,2) NOT NULL,
  `validade` date DEFAULT NULL,
  `usado` tinyint(1) DEFAULT '0',
  `cliente_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `cliente_id` (`cliente_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `editoras` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `enderecos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `tipo_residencia` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo_logradouro` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `logradouro` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `complemento` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bairro` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cep` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cidade` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pais` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'Brasil',
  `observacoes` text COLLATE utf8mb4_unicode_ci,
  `tipo_endereco` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `frase_identificacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `preferencial` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `enderecos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `fornecedores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `grupos_precificacao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `margem_lucro` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nome` (`nome`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `livros` (
  `id` int NOT NULL AUTO_INCREMENT,
  `titulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ano` int NOT NULL,
  `edicao` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isbn` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_paginas` int NOT NULL,
  `sinopse` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `altura` decimal(5,2) NOT NULL,
  `largura` decimal(5,2) NOT NULL,
  `peso` decimal(5,2) NOT NULL,
  `profundidade` decimal(5,2) NOT NULL,
  `codigo_barras` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `autor_id` int NOT NULL,
  `editora_id` int NOT NULL,
  `grupo_precificacao_id` int NOT NULL,
  `quantidade_em_estoque` int NOT NULL DEFAULT '0',
  `preco_venda` decimal(10,2) NOT NULL DEFAULT '0.00',
  `ativo` tinyint(1) DEFAULT '1',
  `motivo_inativacao` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria_inativacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `motivo_ativacao` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria_ativacao` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `isbn` (`isbn`),
  UNIQUE KEY `codigo_barras` (`codigo_barras`),
  KEY `autor_id` (`autor_id`),
  KEY `editora_id` (`editora_id`),
  KEY `grupo_precificacao_id` (`grupo_precificacao_id`),
  CONSTRAINT `livros_ibfk_1` FOREIGN KEY (`autor_id`) REFERENCES `autores` (`id`),
  CONSTRAINT `livros_ibfk_2` FOREIGN KEY (`editora_id`) REFERENCES `editoras` (`id`),
  CONSTRAINT `livros_ibfk_3` FOREIGN KEY (`grupo_precificacao_id`) REFERENCES `grupos_precificacao` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `estoque` (
  `id` int NOT NULL AUTO_INCREMENT,
  `livro_id` int NOT NULL,
  `fornecedor_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `valor_custo` decimal(10,2) NOT NULL,
  `data_entrada` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `livro_id` (`livro_id`),
  KEY `fornecedor_id` (`fornecedor_id`),
  CONSTRAINT `estoque_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `estoque_ibfk_2` FOREIGN KEY (`fornecedor_id`) REFERENCES `fornecedores` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `estoque_chk_1` CHECK ((`quantidade` > 0)),
  CONSTRAINT `estoque_chk_2` CHECK ((`valor_custo` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `livros_categorias` (
  `livro_id` int NOT NULL,
  `categoria_id` int NOT NULL,
  PRIMARY KEY (`livro_id`,`categoria_id`),
  KEY `categoria_id` (`categoria_id`),
  CONSTRAINT `livros_categorias_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE CASCADE,
  CONSTRAINT `livros_categorias_ibfk_2` FOREIGN KEY (`categoria_id`) REFERENCES `categorias` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pedidos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `endereco_id` int NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `frete` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_pedido` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  KEY `endereco_id` (`endereco_id`),
  KEY `idx_pedidos_status_data` (`status`, `data_pedido`),
  CONSTRAINT `pedidos_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`),
  CONSTRAINT `pedidos_ibfk_2` FOREIGN KEY (`endereco_id`) REFERENCES `enderecos` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `itens_pedido` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pedido_id` int NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pedido_id` (`pedido_id`),
  KEY `livro_id` (`livro_id`),
  CONSTRAINT `itens_pedido_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `itens_pedido_ibfk_2` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=50 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `bloqueios_estoque` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `data_bloqueio` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `livro_id` (`livro_id`),
  KEY `session_id` (`session_id`),
  CONSTRAINT `bloqueios_estoque_ibfk_1` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `trocas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pedido_id` int NOT NULL,
  `cliente_id` int NOT NULL,
  `tipo` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ITEM',
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'EM_TROCA',
  `motivo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descricao` text COLLATE utf8mb4_unicode_ci,
  `valor_total` decimal(10,2) NOT NULL DEFAULT '0.00',
  `cupom_gerado_id` int DEFAULT NULL,
  `data_solicitacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_atualizacao` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `pedido_id` (`pedido_id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `trocas_ibfk_1` FOREIGN KEY (`pedido_id`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `trocas_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `itens_troca` (
  `id` int NOT NULL AUTO_INCREMENT,
  `troca_id` int NOT NULL,
  `item_pedido_id` int NOT NULL,
  `livro_id` int NOT NULL,
  `quantidade` int NOT NULL,
  `preco_unitario` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `troca_id` (`troca_id`),
  KEY `item_pedido_id` (`item_pedido_id`),
  KEY `livro_id` (`livro_id`),
  CONSTRAINT `itens_troca_ibfk_1` FOREIGN KEY (`troca_id`) REFERENCES `trocas` (`id`) ON DELETE CASCADE,
  CONSTRAINT `itens_troca_ibfk_2` FOREIGN KEY (`item_pedido_id`) REFERENCES `itens_pedido` (`id`),
  CONSTRAINT `itens_troca_ibfk_3` FOREIGN KEY (`livro_id`) REFERENCES `livros` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `notificacoes_cliente` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cliente_id` int NOT NULL,
  `titulo` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mensagem` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `lida` tinyint(1) NOT NULL DEFAULT '0',
  `data_criacao` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `cliente_id` (`cliente_id`),
  CONSTRAINT `notificacoes_cliente_ibfk_1` FOREIGN KEY (`cliente_id`) REFERENCES `clientes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `logs_transacao` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_responsavel` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `operacao` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entidade` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dados_alterados` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_hora` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================
-- CARGA INICIAL DE DADOS
-- ==============================================================

INSERT INTO `autores` VALUES (5,'Agatha Christie'),(4,'George Orwell'),(1,'Isaac Asimov'),(2,'J.R.R. Tolkien'),(3,'Robert C. Martin');

INSERT INTO `bandeiras` VALUES (3,'Amex'),(4,'Elo'),(5,'Hipercard'),(2,'Mastercard'),(1,'Visa');

INSERT INTO `categorias` VALUES (5,'Distopia'),(2,'Fantasia'),(1,'Ficção Científica'),(4,'Romance'),(6,'Suspense e Mistério'),(3,'Tecnologia e Programação');

INSERT INTO `clientes` VALUES 
(1,'Raul Carlos','Masculino','2019-01-08','04014415040','Fixo','11','92254789','raulcarlos@teste.com.br','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',1,1,'2026-09-18 18:36:58'),
(2,'William Shakespeare','Masculino','2026-09-18','54125478965','Celular','011','964587454','will@teste.com','6b7a8a40eb42d9b6593930c0a4ca9946792e235709bc074ca056d9aefaa37b61',3,1,'2026-09-18 22:02:08'),
(5,'Talita Souza','Feminino','2026-09-16','01541215465','Celular','11','985654121','talita@teste.com','5261af522892402a6834fdfd66463b2cb697f5e16b756ed63c8696681de8cf17',2,1,'2026-09-20 01:21:31'),
(9,'João da Silva','Masculino','1990-05-15','11111111111','Celular','11','999990001','joao.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',2,1,'2026-09-21 18:11:58'),
(10,'Maria Fernanda Souza','Feminino','1985-10-20','22222222222','Celular','21','999990002','maria.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),
(11,'Carlos Costa Silva','Masculino','1995-02-28','33333333333','Celular','31','999990003','carlos.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',0,1,'2026-09-21 18:11:58'),
(12,'Ana Beatriz Lima','Feminino','1992-08-10','44444444444','Celular','41','999990004','ana.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',1,1,'2026-09-21 18:11:58'),
(13,'Pedro Henrique Alves','Masculino','1988-12-05','55555555555','Celular','51','999990005','pedro.mock@email.com','a2ca37fe6fdc490b8f7ce841e1701a169d2b1697c6b5b5c63f94abb8f9b6d6dd',3,1,'2026-09-21 18:11:58');

INSERT INTO `cartoes_credito` VALUES 
(1,1,3,'1111111111111111','raul carlos','12/28','123',1),
(2,1,1,'1245456985471452','raul carlos','12/31','514',0),
(3,1,2,'4512451789562154','raul carlos','12/35','123',0),
(4,2,5,'5487965874541214','will shake','12/28','123',0),
(5,2,4,'9854784578456232','will shake','12/36','854',0),
(6,2,5,'4154784521458745','will shake','12/54','123',0),
(7,2,4,'5412145478451254','will shake','12/32','541',1),
(8,5,3,'1234564454545454','Talita souza','12/56','456',1),
(11,9,1,'1111222233334444','JOAO DA SILVA','12/30','123',1),
(12,10,2,'5555666677778888','MARIA F SOUZA','10/28','456',1),
(13,11,1,'9999000011112222','CARLOS E COSTA','05/29','789',1),
(14,12,3,'3333444455556666','ANA B LIMA','08/27','321',1),
(15,13,2,'7777888899990000','PEDRO H ALVES','11/31','654',0),
(16,13,1,'5412457898563254','não informado','12/35','356',1);

INSERT INTO `cupons` VALUES 
(1,'BEMVINDO10','PROMOCIONAL','PORCENTAGEM',10.00,'2026-12-31',0,NULL),
(2,'LEITORFIEL','PROMOCIONAL','VALOR',15.00,'2026-12-31',0,NULL),
(3,'TROCA03','TROCA','VALOR',45.00,'2026-12-31',0,NULL),
(4,'TROCA04','TROCA','VALOR',100.00,'2026-12-31',0,NULL),
(5,'TROCA07','TROCA','PORCENTAGEM',20.00,'2026-12-31',0,NULL),
(6,'TROCA-TALITA60','TROCA','VALOR',60.75,'2026-12-31',0,5),
(7,'TROCA-JOAO30','TROCA','VALOR',30.60,'2026-12-31',1,9),
(8,'TROCA-MARIA72','TROCA','VALOR',72.00,'2026-12-31',0,10),
(9,'TROCA-CARLOS29','TROCA','VALOR',29.70,'2026-12-31',0,11),
(10,'TROCA-ANA45','TROCA','VALOR',45.90,'2026-12-31',1,12),
(11,'TROCA-PEDRO50','TROCA','VALOR',50.00,'2026-12-31',0,13),
(12,'TROCA-RAUL58','TROCA','VALOR',58.90,'2026-12-31',0,1);

INSERT INTO `editoras` VALUES (1,'Aleph'),(3,'Alta Books'),(4,'Companhia das Letras'),(5,'Globo Livros'),(2,'HarperCollins');

INSERT INTO `enderecos` VALUES 
(1,1,'Casa','Rua','Registro Velho','15','','Jardim Bartira','08151520','São Paulo','SP','Brasil','','Ambos','Casa',1),
(2,2,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),
(3,1,'Casa','Rua','Rua Ilha de Amboino','10','A','Jardim Soares','08460060','São Paulo','sp','Brasil',NULL,'Entrega','Casa',0),
(5,2,'Casa','Rua','Ilha de Amboino','15','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),
(6,2,'Casa','Avenida','Teóphilo Salustiano','215','A','Vila Mogilar','08773080','Mogi das Cruzes','SP','Brasil','Somente entrega','Entrega','Trabalho',0),
(8,2,'Casa','Rua','Rua Registro Velho','1','A','Jardim Bartira','08460380','São Paulo','RS','Brasil','','Ambos','casa na praia',1),
(9,2,'Casa','Rua','Ilha de Amboino','250','','Jardim Soares','08460060','São Paulo','SP','Brasil','endereço de teste','Entrega','casa 2',0),
(10,5,'Casa','Rua','Ilha de Amboino','56','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Ambos','Casa',0),
(11,5,'Casa','Rua','Fernando Malo','15','','Jardim Soares','08460380','São Paulo','SP','Brasil','','Ambos','casa do vizinho',1),
(14,9,'Casa','Rua','das Flores','123','','Centro','01000000','São Paulo','SP','Brasil','Casa verde','Ambos','Minha Casa',1),
(15,10,'Apartamento','Avenida','Paulista','1000','Apto 42','Bela Vista','01310100','São Paulo','SP','Brasil','Portaria 24h','Ambos','Meu Apartamento',1),
(16,11,'Casa','Rua','da Paz','45','','Savassi','30110000','Belo Horizonte','MG','Brasil','','Entrega','Trabalho',1),
(17,11,'Apartamento','Rua','Mato Grosso','200','Apto 10','Barro Preto','30180000','Belo Horizonte','MG','Brasil','','Cobrança','Casa dos Pais',0),
(18,12,'Casa','Travessa','do Sol','99','','Batel','80420000','Curitiba','PR','Brasil','','Ambos','Casa',1),
(20,13,'Casa','Rua','Ilha de Amboino','500','','Jardim Soares','08460060','São Paulo','SP','Brasil','','Entrega','Casa dos pais',1),
(21,13,'Apartamento','Rua','Fernando Malo','45','Bloco B','Jardim Soares','08460380','São Paulo','SP','Brasil','','Cobrança','Casa nova',0),
(23,1,'Casa','Avenida','Cais do Apolo','75','','Recife','50030230','Recife','PE','Brasil','','Ambos','Casa',0),
(24,1,'Sobrado','Praça','Tiradentes','15','','Centro','80020100','Curitiba','PR','Brasil','','Entrega','Trabalho',0);

INSERT INTO `fornecedores` VALUES (2,'Atacadão dos Livros'),(1,'Distribuidora Literária S.A.');

INSERT INTO `grupos_precificacao` VALUES (1,'Lançamento',35.00),(2,'Promoção',10.00),(3,'Padrão',20.00);

INSERT INTO `livros` VALUES 
(1,'Fundação',1951,'1ª Edição','9788576570500',240,'O Império Galáctico está à beira do colapso e Hari Seldon tenta salvar o conhecimento humano.',23.00,16.00,0.45,1.50,'7891000000001',1,1,3,50,30.60,1,NULL,NULL,NULL,NULL),
(2,'O Senhor dos Anéis: A Sociedade do Anel',1954,'Edição Especial','9788595086357',576,'A jornada de Frodo Bolseiro para destruir o Um Anel.',23.00,15.50,0.85,3.50,'7891000000002',2,2,1,30,60.75,1,NULL,NULL,NULL,NULL),
(3,'Clean Code: Habilidades Práticas do Agile Software',2008,'1ª Edição','9788576082675',425,'Boas práticas e diretrizes para escrever códigos limpos e legíveis.',24.00,17.00,0.80,2.50,'7891000000003',3,3,3,100,72.00,1,NULL,NULL,NULL,NULL),
(4,'1984',1949,'Nova Edição','9788535914849',416,'Winston Smith vive sob o olhar opressivo do Grande Irmão em um estado totalitário.',21.00,14.00,0.40,2.00,'7891000000004',4,4,2,20,16.50,1,NULL,NULL,NULL,NULL),
(5,'A Revolução dos Bichos',1945,'Edição de Bolso','9788535909555',152,'Os animais de uma fazenda se rebelam contra os humanos, mas acabam criando uma nova tirania.',21.00,14.00,0.20,1.00,'7891000000005',4,4,3,45,14.40,1,NULL,NULL,NULL,NULL),
(6,'O Assassinato no Expresso do Oriente',1934,'Edição de Colecionador','9788525424522',288,'Hercule Poirot precisa resolver um misterioso assassinato ocorrido a bordo de um luxuoso trem.',23.00,16.00,0.35,1.50,'7891000000006',5,5,1,60,29.70,1,NULL,NULL,NULL,NULL);

INSERT INTO `estoque` VALUES 
(1,1,1,50,25.50,'2026-10-04 05:18:42'),
(2,2,2,30,45.00,'2026-10-04 05:18:42'),
(3,3,1,100,60.00,'2026-10-04 05:18:42'),
(4,4,2,20,15.00,'2026-10-04 05:18:42'),
(5,5,1,45,12.00,'2026-10-04 05:18:42'),
(6,6,2,60,22.00,'2026-10-04 05:18:42');

INSERT INTO `livros_categorias` VALUES (1,1),(4,1),(2,2),(3,3),(6,4),(4,5),(5,5),(6,6);

-- ==============================================================
-- PEDIDOS E ITENS (HISTÓRICO DE VENDAS PARA ANÁLISE E TESTES)
-- ==============================================================

INSERT INTO `pedidos` VALUES 
(1,1,1,145.80,15.00,160.80,'EM_TRANSPORTE','2026-09-02 10:00:00'),
(2,1,1,58.90,10.00,68.90,'ENTREGUE','2026-08-24 15:30:00'),
(3,2,2,145.80,15.00,160.80,'EM_TRANSPORTE','2026-09-02 10:00:00'),
(4,2,2,58.90,10.00,68.90,'ENTREGUE','2026-08-24 15:30:00'),
(5,1,3,72.00,12.50,84.50,'APROVADA','2026-10-04 05:55:02'),
(6,1,1,121.05,17.50,138.55,'APROVADA','2026-10-04 05:56:14'),
(7,1,3,221.25,20.00,241.25,'ENTREGUE','2026-10-04 06:12:49'),
(8,1,3,60.75,12.50,73.25,'ENTREGUE','2026-10-04 06:14:30'),
(9,1,3,105.00,17.50,122.50,'ENTREGUE','2026-10-04 06:21:38'),
-- Massa de dados histórica por meses para o gráfico de linhas (status ENTREGUE)
(10,1,1,121.50,15.00,136.50,'ENTREGUE','2026-05-10 11:00:00'),
(11,2,2,91.80,15.00,106.80,'ENTREGUE','2026-05-20 14:00:00'),
(12,1,1,144.00,10.00,154.00,'ENTREGUE','2026-06-12 09:30:00'),
(13,2,2,59.40,15.00,74.40,'ENTREGUE','2026-06-25 16:00:00'),
(14,1,1,182.25,15.00,197.25,'ENTREGUE','2026-07-08 10:15:00'),
(15,2,2,216.00,10.00,226.00,'ENTREGUE','2026-07-22 17:45:00'),
(16,1,1,99.00,15.00,114.00,'ENTREGUE','2026-08-05 12:00:00'),
(17,2,2,153.00,15.00,168.00,'ENTREGUE','2026-08-18 15:20:00'),
(18,1,1,243.00,10.00,253.00,'ENTREGUE','2026-09-10 13:40:00'),
(19,2,2,288.00,15.00,303.00,'ENTREGUE','2026-09-25 18:00:00'),
(20,1,1,118.80,10.00,128.80,'ENTREGUE','2026-10-05 14:10:00'),
-- Compras com status NÃO ENTREGUE (não devem entrar no gráfico de análise)
(21,2,2,121.50,15.00,136.50,'EM_TRANSPORTE','2026-10-15 16:30:00'),
(22,1,1,72.00,10.00,82.00,'REPROVADA','2026-10-20 11:25:00'),
-- Vendas diversificadas ao longo de todo o ano utilizando TODOS os clientes ativos (IDs 1, 2, 5, 9, 10, 11, 12, 13)
(23,5,10,91.35,12.00,103.35,'ENTREGUE','2026-01-12 10:20:00'),
(24,9,14,144.00,15.00,159.00,'ENTREGUE','2026-01-25 16:40:00'),
(25,10,15,62.70,10.00,72.70,'ENTREGUE','2026-01-29 19:10:00'),
(26,11,16,121.50,18.00,139.50,'ENTREGUE','2026-02-08 11:15:00'),
(27,12,18,101.70,15.00,116.70,'ENTREGUE','2026-02-19 14:30:00'),
(28,13,20,91.80,12.00,103.80,'ENTREGUE','2026-02-26 17:50:00'),
(29,5,11,182.25,12.00,194.25,'ENTREGUE','2026-03-07 09:45:00'),
(30,9,14,89.10,15.00,104.10,'ENTREGUE','2026-03-18 13:20:00'),
(31,10,15,216.00,10.00,226.00,'ENTREGUE','2026-03-27 20:05:00'),
(32,11,16,122.40,18.00,140.40,'ENTREGUE','2026-04-05 10:30:00'),
(33,12,18,132.75,15.00,147.75,'ENTREGUE','2026-04-16 15:10:00'),
(34,13,20,76.50,12.00,88.50,'ENTREGUE','2026-04-28 18:25:00'),
(35,5,10,148.50,12.00,160.50,'ENTREGUE','2026-05-14 11:40:00'),
(36,9,14,144.00,15.00,159.00,'ENTREGUE','2026-05-28 16:00:00'),
(37,10,15,182.25,10.00,192.25,'ENTREGUE','2026-06-09 12:15:00'),
(38,11,16,95.40,18.00,113.40,'ENTREGUE','2026-06-21 17:30:00'),
(39,12,18,153.00,15.00,168.00,'ENTREGUE','2026-07-14 14:20:00'),
(40,13,20,118.80,12.00,130.80,'ENTREGUE','2026-07-29 19:00:00'),
(41,5,11,216.00,12.00,228.00,'ENTREGUE','2026-08-11 10:50:00'),
(42,9,14,121.50,15.00,136.50,'ENTREGUE','2026-08-27 15:45:00'),
(43,10,15,178.20,10.00,188.20,'ENTREGUE','2026-09-06 11:30:00'),
(44,11,16,122.40,18.00,140.40,'ENTREGUE','2026-09-19 16:15:00'),
(45,12,18,144.00,15.00,159.00,'ENTREGUE','2026-10-08 13:10:00'),
(46,13,20,152.10,12.00,164.10,'ENTREGUE','2026-10-18 17:40:00'),
(47,5,10,121.50,12.00,133.50,'APROVADA','2026-10-24 09:30:00'),
(48,13,20,72.00,12.00,84.00,'EM_PROCESSAMENTO','2026-10-27 14:20:00');

INSERT INTO `itens_pedido` VALUES 
(1,1,1,2,72.90),
(2,2,2,1,58.90),
(3,3,1,2,72.90),
(4,4,2,1,58.90),
(5,5,3,1,72.00),
(6,6,1,1,30.60),
(7,6,2,1,60.75),
(8,6,6,1,29.70),
(9,7,3,2,72.00),
(10,7,2,1,60.75),
(11,7,4,1,16.50),
(12,8,2,1,60.75),
(13,9,3,1,72.00),
(14,9,4,2,16.50),
-- Itens das vendas históricas
(15,10,2,2,60.75),
(16,11,1,3,30.60),
(17,12,3,2,72.00),
(18,13,6,2,29.70),
(19,14,2,3,60.75),
(20,15,3,3,72.00),
(21,16,4,6,16.50),
(22,17,1,5,30.60),
(23,18,2,4,60.75),
(24,19,3,4,72.00),
(25,20,6,4,29.70),
(26,21,2,2,60.75),
(27,22,3,1,72.00),
-- Itens dos pedidos diversificados (Janeiro a Outubro de 2026)
(28,23,1,1,30.60),
(29,23,2,1,60.75),
(30,24,3,2,72.00),
(31,25,4,2,16.50),
(32,25,6,1,29.70),
(33,26,2,2,60.75),
(34,27,3,1,72.00),
(35,27,6,1,29.70),
(36,28,1,3,30.60),
(37,29,2,3,60.75),
(38,30,6,3,29.70),
(39,31,3,3,72.00),
(40,32,1,4,30.60),
(41,33,2,1,60.75),
(42,33,3,1,72.00),
(43,34,4,3,16.50),
(44,34,5,2,13.50),
(45,35,6,5,29.70),
(46,36,3,2,72.00),
(47,37,2,3,60.75),
(48,38,4,4,16.50),
(49,38,5,2,14.70),
(50,39,1,5,30.60),
(51,40,6,4,29.70),
(52,41,3,3,72.00),
(53,42,2,2,60.75),
(54,43,6,6,29.70),
(55,44,1,4,30.60),
(56,45,3,2,72.00),
(57,46,1,3,30.60),
(58,46,2,1,60.30),
(59,47,2,2,60.75),
(60,48,3,1,72.00);

-- Amostra inicial de Trocas diversificadas por cliente e data
INSERT INTO `trocas` VALUES 
(1,2,1,'ITEM','EM_TROCA','Produto com defeito','Capa rasgada na lateral',58.90,NULL,'2026-09-01 10:00:00','2026-09-01 10:00:00'),
(2,4,2,'ITEM','TROCA_AUTORIZADA','Item errado recebido','Recebi edição diferente',58.90,NULL,'2026-08-30 14:00:00','2026-09-02 09:00:00'),
(3,23,5,'ITEM','TROCADO','Produto com defeito','Páginas iniciais descolando',60.75,6,'2026-02-02 11:20:00','2026-02-05 16:00:00'),
(4,30,9,'ITEM','TROCA_AUTORIZADA','Arrependimento (até 7 dias)','Comprei o exemplar duplicado por engano',29.70,NULL,'2026-03-22 15:10:00','2026-03-24 10:30:00'),
(5,37,10,'ITEM','EM_TROCA','Produto com defeito','Amassado no transporte na sobrecapa',60.75,NULL,'2026-06-15 09:45:00','2026-06-15 09:45:00'),
(6,40,13,'ITEM','EM_TROCA','Item errado recebido','Solicitei versão capa dura',29.70,NULL,'2026-08-03 14:30:00','2026-08-03 14:30:00');

INSERT INTO `itens_troca` VALUES 
(1,1,2,2,1,58.90),
(2,2,4,2,1,58.90),
(3,3,29,2,1,60.75),
(4,4,38,6,1,29.70),
(5,5,47,2,1,60.75),
(6,6,51,6,1,29.70);

-- Amostra inicial de Notificações
INSERT INTO `notificacoes_cliente` VALUES 
(1,2,'Troca Autorizada','Sua solicitação de troca do pedido #4 foi autorizada. Por favor, envie o item de volta.',0,'2026-09-02 09:00:00');

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
