-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 30/09/2025 às 00:34
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `bd_inventario`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `categoria`
--

CREATE TABLE `categoria` (
  `id_categoria` int(11) NOT NULL,
  `nome_categoria` varchar(100) NOT NULL,
  `descricao_categoria` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `categoria`
--

INSERT INTO `categoria` (`id_categoria`, `nome_categoria`, `descricao_categoria`) VALUES
(3014, 'Material Educativo e Esportivo', 'Itens para atividades esportivas e educativas'),
(3016, 'Material de Expediente', 'Materiais de escritório e uso administrativo'),
(3017, 'Material de Processamento de Dados', 'Equipamentos e componentes de informática'),
(3021, 'Material de Copa e Cozinha', 'Itens para copa e cozinha'),
(3022, 'Material de Limpeza e Higienização', 'Produtos de limpeza e higiene'),
(3024, 'Material para Manutenção de Bens Imóveis', 'Materiais de manutenção predial'),
(3026, 'Material Elétrico e Eletrônico', 'Componentes elétricos e eletrônicos'),
(3035, 'Material Laboratorial', 'Material para atividades laboratoriais');

-- --------------------------------------------------------

--
-- Estrutura para tabela `item`
--

CREATE TABLE `item` (
  `numero_tombamento` int(11) NOT NULL,
  `nome_item` varchar(100) NOT NULL,
  `descricao_item` varchar(255) DEFAULT NULL,
  `unidade_de_medida` varchar(50) DEFAULT NULL,
  `status_item` varchar(20) DEFAULT NULL CHECK (`status_item` in ('ATIVO','INATIVO','DESATIVADO')),
  `data_aquisicao` date DEFAULT NULL,
  `id_localizacao` int(11) DEFAULT NULL,
  `id_categoria` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `item`
--

INSERT INTO `item` (`numero_tombamento`, `nome_item`, `descricao_item`, `unidade_de_medida`, `status_item`, `data_aquisicao`, `id_localizacao`, `id_categoria`) VALUES
(2147483647, 'Lapiseira 0.7mm', 'LAPISEIRA 0.7 MM COM BORRACHA', 'UNIDADE', 'ATIVO', '2022-01-13', 1, 3016);

-- --------------------------------------------------------

--
-- Estrutura para tabela `localizacao`
--

CREATE TABLE `localizacao` (
  `id_localizacao` int(11) NOT NULL,
  `nome_local` varchar(100) NOT NULL,
  `descricao_local` varchar(255) DEFAULT NULL,
  `responsavel` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `localizacao`
--

INSERT INTO `localizacao` (`id_localizacao`, `nome_local`, `descricao_local`, `responsavel`) VALUES
(1, 'Almoxarifado Central', 'Depósito principal', 'Carlos Silva'),
(2, 'Laboratório de Informática', 'Sala de computadores', 'Mariana Souza'),
(3, 'Quadra de Esportes', 'Espaço esportivo', 'João Pereira'),
(4, 'Secretaria Acadêmica', 'Setor administrativo', 'Ana Lima');

-- --------------------------------------------------------

--
-- Estrutura para tabela `movimentacao`
--

CREATE TABLE `movimentacao` (
  `id_movimentacao` int(11) NOT NULL,
  `tipo_movimentacao` varchar(20) DEFAULT NULL CHECK (`tipo_movimentacao` in ('ENTRADA','SAIDA','TRANSFERENCIA')),
  `data_movimentacao` date DEFAULT NULL,
  `siape` int(11) DEFAULT NULL,
  `id_local_origem` int(11) DEFAULT NULL,
  `id_local_destino` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `movimentacao`
--

INSERT INTO `movimentacao` (`id_movimentacao`, `tipo_movimentacao`, `data_movimentacao`, `siape`, `id_local_origem`, `id_local_destino`) VALUES
(1, 'ENTRADA', '2025-09-01', 1001, NULL, 1),
(2, 'SAIDA', '2025-09-02', 1002, 1, 2),
(3, 'TRANSFERENCIA', '2025-09-03', 1001, 1, 3),
(4, 'ENTRADA', '2025-09-04', 1002, NULL, 4),
(5, 'SAIDA', '2025-09-05', 1001, 4, 2),
(6, 'TRANSFERENCIA', '2025-09-06', 1002, 2, 3),
(7, 'ENTRADA', '2025-09-07', 1001, NULL, 1),
(8, 'SAIDA', '2025-09-08', 1002, 1, 4),
(9, 'TRANSFERENCIA', '2025-09-09', 1001, 3, 2),
(10, 'SAIDA', '2025-09-10', 1002, 2, 3);

-- --------------------------------------------------------

--
-- Estrutura para tabela `movimentacao_item`
--

CREATE TABLE `movimentacao_item` (
  `id_movimentacao` int(11) NOT NULL,
  `numero_tombamento` int(11) NOT NULL,
  `quantidade` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `movimentacao_item`
--

INSERT INTO `movimentacao_item` (`id_movimentacao`, `numero_tombamento`, `quantidade`) VALUES
(1, 2147483647, 20),
(2, 2147483647, 5),
(3, 2147483647, 3),
(4, 2147483647, 15),
(5, 2147483647, 2),
(6, 2147483647, 7),
(7, 2147483647, 10),
(8, 2147483647, 4),
(9, 2147483647, 6),
(10, 2147483647, 8);

-- --------------------------------------------------------

--
-- Estrutura para tabela `usuario`
--

CREATE TABLE `usuario` (
  `siape` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `cargo` varchar(50) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `senha` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `usuario`
--

INSERT INTO `usuario` (`siape`, `nome`, `cargo`, `email`, `senha`) VALUES
(1001, 'Administrador Teste', 'Administrador', 'admin@ifpr.edu.br', '123456'),
(1002, 'Usuario Teste', 'Assistente', 'usuario@ifpr.edu.br', '654321');

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `categoria`
--
ALTER TABLE `categoria`
  ADD PRIMARY KEY (`id_categoria`);

--
-- Índices de tabela `item`
--
ALTER TABLE `item`
  ADD PRIMARY KEY (`numero_tombamento`),
  ADD KEY `id_localizacao` (`id_localizacao`),
  ADD KEY `id_categoria` (`id_categoria`);

--
-- Índices de tabela `localizacao`
--
ALTER TABLE `localizacao`
  ADD PRIMARY KEY (`id_localizacao`);

--
-- Índices de tabela `movimentacao`
--
ALTER TABLE `movimentacao`
  ADD PRIMARY KEY (`id_movimentacao`),
  ADD KEY `siape` (`siape`),
  ADD KEY `id_local_origem` (`id_local_origem`),
  ADD KEY `id_local_destino` (`id_local_destino`);

--
-- Índices de tabela `movimentacao_item`
--
ALTER TABLE `movimentacao_item`
  ADD PRIMARY KEY (`id_movimentacao`,`numero_tombamento`),
  ADD KEY `numero_tombamento` (`numero_tombamento`);

--
-- Índices de tabela `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`siape`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `item`
--
ALTER TABLE `item`
  ADD CONSTRAINT `item_ibfk_1` FOREIGN KEY (`id_localizacao`) REFERENCES `localizacao` (`id_localizacao`),
  ADD CONSTRAINT `item_ibfk_2` FOREIGN KEY (`id_categoria`) REFERENCES `categoria` (`id_categoria`);

--
-- Restrições para tabelas `movimentacao`
--
ALTER TABLE `movimentacao`
  ADD CONSTRAINT `movimentacao_ibfk_1` FOREIGN KEY (`siape`) REFERENCES `usuario` (`siape`),
  ADD CONSTRAINT `movimentacao_ibfk_2` FOREIGN KEY (`id_local_origem`) REFERENCES `localizacao` (`id_localizacao`),
  ADD CONSTRAINT `movimentacao_ibfk_3` FOREIGN KEY (`id_local_destino`) REFERENCES `localizacao` (`id_localizacao`);

--
-- Restrições para tabelas `movimentacao_item`
--
ALTER TABLE `movimentacao_item`
  ADD CONSTRAINT `movimentacao_item_ibfk_1` FOREIGN KEY (`id_movimentacao`) REFERENCES `movimentacao` (`id_movimentacao`),
  ADD CONSTRAINT `movimentacao_item_ibfk_2` FOREIGN KEY (`numero_tombamento`) REFERENCES `item` (`numero_tombamento`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
