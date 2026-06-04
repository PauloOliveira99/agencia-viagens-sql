-- Projeto: Banco de Dados para Agencia de Viagens
-- Modelo fisico com rastreabilidade financeira da venda
-- SGBD sugerido: PostgreSQL ou MySQL 8+ com pequenos ajustes de dialeto, se necessario.

CREATE TABLE cliente (
    id_cliente INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(120) UNIQUE,
    data_cadastro DATE NOT NULL
);

CREATE TABLE vendedor (
    matricula INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(11) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(120) UNIQUE NOT NULL,
    data_admissao DATE NOT NULL
);

CREATE TABLE fornecedor (
    id_fornecedor INT PRIMARY KEY,
    nome_fantasia VARCHAR(100) NOT NULL,
    razao_social VARCHAR(150) NOT NULL,
    cnpj VARCHAR(14) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(120) UNIQUE
);

CREATE TABLE servico (
    id_servico INT PRIMARY KEY,
    id_fornecedor INT NOT NULL,
    nome_servico VARCHAR(120) NOT NULL,
    tipo_servico VARCHAR(30) NOT NULL,
    descricao VARCHAR(255),
    custo_base DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_servico_custo_base CHECK (custo_base >= 0),
    CONSTRAINT ck_servico_tipo CHECK (
        tipo_servico IN ('HOSPEDAGEM', 'PASSAGEM', 'PASSEIO', 'SEGURO', 'TRANSFER', 'OUTRO')
    ),
    CONSTRAINT fk_servico_fornecedor
        FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor(id_fornecedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE pacote (
    id_pacote INT PRIMARY KEY,
    nome_pacote VARCHAR(120) NOT NULL,
    descricao VARCHAR(255),
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    preco_venda DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT ck_pacote_datas CHECK (data_fim >= data_inicio),
    CONSTRAINT ck_pacote_preco CHECK (preco_venda >= 0),
    CONSTRAINT ck_pacote_status CHECK (status IN ('ATIVO', 'INATIVO', 'ESGOTADO'))
);

CREATE TABLE pacote_servico (
    id_pacote INT NOT NULL,
    id_servico INT NOT NULL,
    quantidade INT NOT NULL,
    custo_negociado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_pacote, id_servico),
    CONSTRAINT ck_pacote_servico_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_pacote_servico_custo CHECK (custo_negociado >= 0),
    CONSTRAINT fk_pacote_servico_pacote
        FOREIGN KEY (id_pacote)
        REFERENCES pacote(id_pacote)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_pacote_servico_servico
        FOREIGN KEY (id_servico)
        REFERENCES servico(id_servico)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE venda (
    id_venda INT PRIMARY KEY,
    id_cliente INT NOT NULL,
    matricula_vendedor INT NOT NULL,
    id_pacote INT NOT NULL,
    data_venda DATE NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT ck_venda_valor_total CHECK (valor_total >= 0),
    CONSTRAINT ck_venda_status CHECK (status IN ('ABERTA', 'CONFIRMADA', 'CANCELADA')),
    CONSTRAINT fk_venda_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_venda_vendedor
        FOREIGN KEY (matricula_vendedor)
        REFERENCES vendedor(matricula)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_venda_pacote
        FOREIGN KEY (id_pacote)
        REFERENCES pacote(id_pacote)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE recebimento (
    id_recebimento INT PRIMARY KEY,
    id_venda INT NOT NULL,
    data_recebimento DATE NOT NULL,
    forma_pagamento VARCHAR(30) NOT NULL,
    valor_recebido DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT ck_recebimento_valor CHECK (valor_recebido > 0),
    CONSTRAINT ck_recebimento_forma CHECK (
        forma_pagamento IN ('PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO', 'BOLETO', 'DINHEIRO')
    ),
    CONSTRAINT ck_recebimento_status CHECK (status IN ('PENDENTE', 'CONFIRMADO', 'CANCELADO')),
    CONSTRAINT fk_recebimento_venda
        FOREIGN KEY (id_venda)
        REFERENCES venda(id_venda)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE pagamento_fornecedor (
    id_pagamento_fornecedor INT PRIMARY KEY,
    id_venda INT NOT NULL,
    id_fornecedor INT NOT NULL,
    data_pagamento DATE NOT NULL,
    valor_custo DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT ck_pagamento_fornecedor_valor CHECK (valor_custo > 0),
    CONSTRAINT ck_pagamento_fornecedor_status CHECK (status IN ('PENDENTE', 'PAGO', 'CANCELADO')),
    CONSTRAINT fk_pagamento_fornecedor_venda
        FOREIGN KEY (id_venda)
        REFERENCES venda(id_venda)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pagamento_fornecedor_fornecedor
        FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedor(id_fornecedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE comissao (
    id_comissao INT PRIMARY KEY,
    id_venda INT UNIQUE NOT NULL,
    matricula_vendedor INT NOT NULL,
    percentual DECIMAL(5,2) NOT NULL,
    valor_comissao DECIMAL(10,2) NOT NULL,
    data_lancamento DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT ck_comissao_percentual CHECK (percentual >= 0 AND percentual <= 100),
    CONSTRAINT ck_comissao_valor CHECK (valor_comissao >= 0),
    CONSTRAINT ck_comissao_status CHECK (status IN ('A_PAGAR', 'PAGA', 'CANCELADA')),
    CONSTRAINT fk_comissao_venda
        FOREIGN KEY (id_venda)
        REFERENCES venda(id_venda)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_comissao_vendedor
        FOREIGN KEY (matricula_vendedor)
        REFERENCES vendedor(matricula)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

INSERT INTO cliente (id_cliente, nome, cpf, telefone, email, data_cadastro) VALUES
(1, 'Ana Carolina Souza', '12345678901', '11999990000', 'ana.souza@email.com', '2026-05-01'),
(2, 'Bruno Lima Torres', '98765432100', '21988887777', 'bruno.torres@email.com', '2026-05-02');

INSERT INTO vendedor (matricula, nome, cpf, telefone, email, data_admissao) VALUES
(101, 'Mariana Costa', '11122233344', '11977776666', 'mariana.costa@agencia.com', '2025-01-10'),
(102, 'Carlos Mendes', '55566677788', '11966665555', 'carlos.mendes@agencia.com', '2025-02-15');

INSERT INTO fornecedor (id_fornecedor, nome_fantasia, razao_social, cnpj, telefone, email) VALUES
(1, 'Hotel Sol Azul', 'Hotel Sol Azul Ltda', '12345678000190', '1133334444', 'reservas@solazul.com'),
(2, 'TransTur Viagens', 'TransTur Transporte Turistico Ltda', '98765432000155', '1144443333', 'financeiro@transtur.com');

INSERT INTO servico (id_servico, id_fornecedor, nome_servico, tipo_servico, descricao, custo_base) VALUES
(1, 1, 'Hospedagem 3 noites', 'HOSPEDAGEM', 'Hospedagem em quarto duplo com cafe da manha', 1200.00),
(2, 2, 'Transfer aeroporto hotel', 'TRANSFER', 'Transporte de ida e volta aeroporto-hotel', 350.00),
(3, 2, 'Passeio historico guiado', 'PASSEIO', 'Passeio guiado de meio periodo', 280.00);

INSERT INTO pacote (id_pacote, nome_pacote, descricao, data_inicio, data_fim, preco_venda, status) VALUES
(1, 'Pacote Salvador Essencial', 'Hospedagem, transfer e passeio guiado em Salvador', '2026-07-10', '2026-07-13', 2200.00, 'ATIVO');

INSERT INTO pacote_servico (id_pacote, id_servico, quantidade, custo_negociado) VALUES
(1, 1, 1, 1150.00),
(1, 2, 1, 320.00),
(1, 3, 1, 250.00);

INSERT INTO venda (id_venda, id_cliente, matricula_vendedor, id_pacote, data_venda, valor_total, status) VALUES
(1, 1, 101, 1, '2026-06-03', 2200.00, 'CONFIRMADA');

INSERT INTO recebimento (id_recebimento, id_venda, data_recebimento, forma_pagamento, valor_recebido, status) VALUES
(1, 1, '2026-06-03', 'PIX', 2200.00, 'CONFIRMADO');

INSERT INTO pagamento_fornecedor (id_pagamento_fornecedor, id_venda, id_fornecedor, data_pagamento, valor_custo, status) VALUES
(1, 1, 1, '2026-06-05', 1150.00, 'PENDENTE'),
(2, 1, 2, '2026-06-05', 570.00, 'PENDENTE');

INSERT INTO comissao (id_comissao, id_venda, matricula_vendedor, percentual, valor_comissao, data_lancamento, status) VALUES
(1, 1, 101, 10.00, 220.00, '2026-06-03', 'A_PAGAR');

-- Consulta DQL de rastreabilidade financeira da venda.
-- Mostra venda, vendedor, cliente, valor recebido do cliente, custo dos fornecedores e comissao.
SELECT
    v.data_venda AS data_da_venda,
    ven.nome AS nome_do_vendedor,
    cli.nome AS nome_do_cliente,
    rec.valor_total_pago_cliente,
    pag.valor_de_custo_do_fornecedor,
    com.valor_da_comissao_do_consultor
FROM venda v
JOIN vendedor ven
    ON ven.matricula = v.matricula_vendedor
JOIN cliente cli
    ON cli.id_cliente = v.id_cliente
LEFT JOIN (
    SELECT id_venda, SUM(valor_recebido) AS valor_total_pago_cliente
    FROM recebimento
    WHERE status = 'CONFIRMADO'
    GROUP BY id_venda
) rec
    ON rec.id_venda = v.id_venda
LEFT JOIN (
    SELECT id_venda, SUM(valor_custo) AS valor_de_custo_do_fornecedor
    FROM pagamento_fornecedor
    WHERE status IN ('PENDENTE', 'PAGO')
    GROUP BY id_venda
) pag
    ON pag.id_venda = v.id_venda
LEFT JOIN (
    SELECT id_venda, SUM(valor_comissao) AS valor_da_comissao_do_consultor
    FROM comissao
    WHERE status IN ('A_PAGAR', 'PAGA')
    GROUP BY id_venda
) com
    ON com.id_venda = v.id_venda
WHERE v.id_venda = 1;
