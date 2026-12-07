CREATE DATABASE IF NOT EXISTS iesi_e3_casos_teste CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE iesi_e3_casos_teste;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS CasoRequisito;
DROP TABLE IF EXISTS Requisito;
DROP TABLE IF EXISTS Defeito;
DROP TABLE IF EXISTS ExecucaoTeste;
DROP TABLE IF EXISTS PlanoCaso;
DROP TABLE IF EXISTS PlanoTeste;
DROP TABLE IF EXISTS CasoTeste;
DROP TABLE IF EXISTS Versao;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE Versao (
  idVersao INT AUTO_INCREMENT PRIMARY KEY,
  numero VARCHAR(20) NOT NULL UNIQUE,
  dataLancamento DATE NOT NULL,
  estado ENUM('PUBLICADA','EM_TESTE','DESCONTINUADA') NOT NULL,
  notas VARCHAR(200)
) ENGINE=InnoDB;

CREATE TABLE PlanoTeste (
  idPlano INT AUTO_INCREMENT PRIMARY KEY,
  idVersao INT NOT NULL,
  codigo VARCHAR(15) NOT NULL UNIQUE,
  titulo VARCHAR(120) NOT NULL,
  objetivo TEXT NOT NULL,
  estado ENUM('RASCUNHO','EM_EXECUCAO','CONCLUIDO') NOT NULL,
  dataCriacao DATE NOT NULL,
  CONSTRAINT fk_plano_versao FOREIGN KEY (idVersao) REFERENCES Versao(idVersao)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE CasoTeste (
  idCaso INT AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(15) NOT NULL UNIQUE,
  modulo VARCHAR(40) NOT NULL,
  titulo VARCHAR(140) NOT NULL,
  tipo ENUM('FUNCIONAL','SEGURANCA','REGRESSAO','DESEMPENHO','USABILIDADE') NOT NULL,
  prioridade ENUM('BAIXA','MEDIA','ALTA') NOT NULL,
  preCondicao TEXT NOT NULL,
  passos TEXT NOT NULL,
  resultadoEsperado TEXT NOT NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT chk_caso_ativo CHECK (ativo IN (0,1))
) ENGINE=InnoDB;

-- Tabela associativa materializa a relacao N:N entre planos e casos.
CREATE TABLE PlanoCaso (
  idPlano INT NOT NULL,
  idCaso INT NOT NULL,
  ordem INT NOT NULL,
  obrigatorio TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (idPlano,idCaso),
  CONSTRAINT fk_pc_plano FOREIGN KEY (idPlano) REFERENCES PlanoTeste(idPlano)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pc_caso FOREIGN KEY (idCaso) REFERENCES CasoTeste(idCaso)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_pc_ordem CHECK (ordem>0),
  CONSTRAINT chk_pc_obrigatorio CHECK (obrigatorio IN (0,1))
) ENGINE=InnoDB;

CREATE TABLE ExecucaoTeste (
  idExecucao INT AUTO_INCREMENT PRIMARY KEY,
  idPlano INT NOT NULL,
  idCaso INT NOT NULL,
  dataExecucao DATETIME NOT NULL,
  executadoPor VARCHAR(90) NOT NULL,
  resultado ENUM('APROVADO','REPROVADO','BLOQUEADO') NOT NULL,
  observado TEXT NOT NULL,
  duracaoSegundos INT NOT NULL,
  CONSTRAINT fk_exec_plano_caso FOREIGN KEY (idPlano,idCaso)
    REFERENCES PlanoCaso(idPlano,idCaso) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_duracao CHECK (duracaoSegundos>=0),
  INDEX idx_exec_data(dataExecucao),
  INDEX idx_exec_plano(idPlano)
) ENGINE=InnoDB;

CREATE TABLE Defeito (
  idDefeito INT AUTO_INCREMENT PRIMARY KEY,
  idExecucao INT NOT NULL,
  codigo VARCHAR(15) NOT NULL UNIQUE,
  titulo VARCHAR(160) NOT NULL,
  gravidade ENUM('BAIXA','MEDIA','ALTA','CRITICA') NOT NULL,
  estado ENUM('ABERTO','EM_CORRECAO','RESOLVIDO') NOT NULL,
  dataAbertura DATE NOT NULL,
  descricao TEXT NOT NULL,
  CONSTRAINT fk_defeito_exec FOREIGN KEY (idExecucao)
    REFERENCES ExecucaoTeste(idExecucao) ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_defeito_estado(estado)
) ENGINE=InnoDB;


-- Rastreabilidade opcional, mas útil, entre necessidades e casos de teste.
CREATE TABLE Requisito (
 idRequisito INT AUTO_INCREMENT PRIMARY KEY,
 codigo VARCHAR(15) NOT NULL UNIQUE,
 modulo VARCHAR(50) NOT NULL,
 descricao VARCHAR(250) NOT NULL,
 criticidade ENUM('BAIXA','MEDIA','ALTA') NOT NULL,
 estado ENUM('ATIVO','SUSPENSO') NOT NULL,
 INDEX idx_req_modulo(modulo)
) ENGINE=InnoDB;

CREATE TABLE CasoRequisito (
 idRequisito INT NOT NULL,
 idCaso INT NOT NULL,
 cobertura ENUM('DIRETA','PARCIAL') NOT NULL,
 PRIMARY KEY (idRequisito,idCaso),
 CONSTRAINT fk_cr_requisito FOREIGN KEY (idRequisito) REFERENCES Requisito(idRequisito) ON DELETE RESTRICT,
 CONSTRAINT fk_cr_caso FOREIGN KEY (idCaso) REFERENCES CasoTeste(idCaso) ON DELETE RESTRICT
) ENGINE=InnoDB;


-- Conjunto fictício, concebido para demonstrar e testar a estrutura do E3.
USE iesi_e3_casos_teste;

-- Versao: 20 registos.
INSERT INTO Versao (idVersao, numero, dataLancamento, estado, notas) VALUES
  (1, '1.0.0', '2025-01-12', 'PUBLICADA', 'Iteração 01 do portal interno'),
  (2, '1.1.0', '2025-02-12', 'PUBLICADA', 'Iteração 02 do portal interno'),
  (3, '1.2.0', '2025-03-12', 'PUBLICADA', 'Iteração 03 do portal interno'),
  (4, '1.3.0', '2025-04-12', 'PUBLICADA', 'Iteração 04 do portal interno'),
  (5, '1.4.0', '2025-05-12', 'PUBLICADA', 'Iteração 05 do portal interno'),
  (6, '1.5.0', '2025-06-12', 'PUBLICADA', 'Iteração 06 do portal interno'),
  (7, '1.6.0', '2025-07-12', 'PUBLICADA', 'Iteração 07 do portal interno'),
  (8, '1.7.0', '2025-08-12', 'PUBLICADA', 'Iteração 08 do portal interno'),
  (9, '1.8.0', '2025-09-12', 'PUBLICADA', 'Iteração 09 do portal interno'),
  (10, '1.9.0', '2025-10-12', 'PUBLICADA', 'Iteração 10 do portal interno'),
  (11, '2.0.0', '2025-11-12', 'PUBLICADA', 'Iteração 11 do portal interno'),
  (12, '2.1.0', '2025-12-12', 'PUBLICADA', 'Iteração 12 do portal interno'),
  (13, '2.2.0', '2026-01-12', 'PUBLICADA', 'Iteração 13 do portal interno'),
  (14, '2.3.0', '2026-02-12', 'PUBLICADA', 'Iteração 14 do portal interno'),
  (15, '2.4.0', '2026-03-12', 'PUBLICADA', 'Iteração 15 do portal interno'),
  (16, '2.5.0', '2026-04-12', 'PUBLICADA', 'Iteração 16 do portal interno'),
  (17, '2.6.0', '2026-05-12', 'PUBLICADA', 'Iteração 17 do portal interno'),
  (18, '2.7.0', '2026-06-12', 'PUBLICADA', 'Iteração 18 do portal interno'),
  (19, '2.8.0', '2026-07-12', 'EM_TESTE', 'Iteração 19 do portal interno'),
  (20, '2.9.0', '2026-08-12', 'EM_TESTE', 'Iteração 20 do portal interno');


-- PlanoTeste: 20 registos.
INSERT INTO PlanoTeste (idPlano, idVersao, codigo, titulo, objetivo, estado, dataCriacao) VALUES
  (1, 1, 'PL-001', 'Plano de validação 1.0.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-01-04'),
  (2, 2, 'PL-002', 'Plano de validação 1.1.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-02-04'),
  (3, 3, 'PL-003', 'Plano de validação 1.2.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-03-04'),
  (4, 4, 'PL-004', 'Plano de validação 1.3.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-04-04'),
  (5, 5, 'PL-005', 'Plano de validação 1.4.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-05-04'),
  (6, 6, 'PL-006', 'Plano de validação 1.5.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-06-04'),
  (7, 7, 'PL-007', 'Plano de validação 1.6.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-07-04'),
  (8, 8, 'PL-008', 'Plano de validação 1.7.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-08-04'),
  (9, 9, 'PL-009', 'Plano de validação 1.8.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-09-04'),
  (10, 10, 'PL-010', 'Plano de validação 1.9.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-10-04'),
  (11, 11, 'PL-011', 'Plano de validação 2.0.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-11-04'),
  (12, 12, 'PL-012', 'Plano de validação 2.1.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2025-12-04'),
  (13, 13, 'PL-013', 'Plano de validação 2.2.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2026-01-04'),
  (14, 14, 'PL-014', 'Plano de validação 2.3.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2026-02-04'),
  (15, 15, 'PL-015', 'Plano de validação 2.4.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2026-03-04'),
  (16, 16, 'PL-016', 'Plano de validação 2.5.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2026-04-04'),
  (17, 17, 'PL-017', 'Plano de validação 2.6.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'CONCLUIDO', '2026-05-04'),
  (18, 18, 'PL-018', 'Plano de validação 2.7.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'EM_EXECUCAO', '2026-06-04'),
  (19, 19, 'PL-019', 'Plano de validação 2.8.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'EM_EXECUCAO', '2026-07-04'),
  (20, 20, 'PL-020', 'Plano de validação 2.9.0', 'Validar funcionalidades principais e regressões antes da disponibilização.', 'EM_EXECUCAO', '2026-08-04');


-- CasoTeste: 30 registos.
INSERT INTO CasoTeste (idCaso, codigo, modulo, titulo, tipo, prioridade, preCondicao, passos, resultadoEsperado, ativo) VALUES
  (1, 'CT-001', 'Autenticação', 'Iniciar sessão com credenciais válidas', 'FUNCIONAL', 'ALTA', 'Conta de testes ativa e sem sessão iniciada.', '1. Abrir o formulário de acesso.
2. Introduzir email e palavra-passe válidos.
3. Selecionar Entrar.', 'É criada uma sessão válida e é apresentado o painel principal.', 1),
  (2, 'CT-002', 'Autenticação', 'Rejeitar palavra-passe incorreta', 'SEGURANCA', 'ALTA', 'Conta ativa existente; palavra-passe de teste inválida conhecida.', '1. Abrir acesso.
2. Introduzir email válido e palavra-passe incorreta.
3. Confirmar.', 'A autenticação é rejeitada sem revelar credenciais e sem criar sessão.', 1),
  (3, 'CT-003', 'Autenticação', 'Recuperar palavra-passe com email registado', 'FUNCIONAL', 'MEDIA', 'Conta com email de recuperação configurado.', '1. Abrir Recuperar acesso.
2. Introduzir email registado.
3. Enviar pedido.', 'É apresentada confirmação genérica e gerado pedido de recuperação.', 1),
  (4, 'CT-004', 'Autenticação', 'Bloquear acesso após tentativas repetidas', 'SEGURANCA', 'ALTA', 'Conta ativa e sem bloqueio.', '1. Introduzir palavra-passe incorreta repetidamente.
2. Ultrapassar o limite de tentativas definido.
3. Tentar novo acesso.', 'O acesso fica temporariamente bloqueado e é exibida mensagem apropriada.', 1),
  (5, 'CT-005', 'Autenticação', 'Terminar sessão de utilizador', 'REGRESSAO', 'MEDIA', 'Sessão válida iniciada.', '1. Abrir menu da conta.
2. Selecionar Terminar sessão.
3. Tentar abrir área privada.', 'A sessão termina e o acesso à área protegida é recusado.', 1),
  (6, 'CT-006', 'Inspeções', 'Criar inspeção com campos obrigatórios', 'FUNCIONAL', 'ALTA', 'Utilizador com permissões de registo; dados de inspeção válidos.', '1. Abrir Nova inspeção.
2. Preencher máquina, data e observações.
3. Gravar.', 'A inspeção é criada, recebe identificador e aparece na listagem.', 1),
  (7, 'CT-007', 'Inspeções', 'Impedir inspeção sem data', 'FUNCIONAL', 'ALTA', 'Formulário de nova inspeção disponível.', '1. Criar inspeção.
2. Deixar data obrigatória em branco.
3. Gravar.', 'O sistema assinala o campo data e não cria registo inválido.', 1),
  (8, 'CT-008', 'Inspeções', 'Editar observações de inspeção', 'FUNCIONAL', 'MEDIA', 'Inspeção previamente gravada e com edição autorizada.', '1. Abrir a inspeção.
2. Alterar observações.
3. Guardar e reabrir.', 'As observações atualizadas permanecem visíveis e a alteração fica registada.', 1),
  (9, 'CT-009', 'Inspeções', 'Consultar lista de inspeções', 'REGRESSAO', 'ALTA', 'Existem pelo menos cinco inspeções registadas.', '1. Abrir lista de inspeções.
2. Percorrer os registos.
3. Abrir o detalhe de um deles.', 'Os registos apresentados correspondem aos dados armazenados.', 1),
  (10, 'CT-010', 'Inspeções', 'Filtrar inspeções por estado', 'FUNCIONAL', 'MEDIA', 'Existem inspeções abertas e concluídas.', '1. Abrir a listagem.
2. Selecionar o filtro Concluída.
3. Verificar resultados.', 'São apresentadas apenas inspeções concluídas.', 1),
  (11, 'CT-011', 'Inspeções', 'Anexar documento a inspeção', 'FUNCIONAL', 'MEDIA', 'Inspeção existente e ficheiro de amostra permitido.', '1. Abrir a inspeção.
2. Anexar PDF de teste.
3. Confirmar e reabrir.', 'O anexo aparece associado à inspeção correta.', 1),
  (12, 'CT-012', 'Inspeções', 'Eliminar rascunho de inspeção', 'REGRESSAO', 'MEDIA', 'Existe inspeção em rascunho, sem aprovação.', '1. Abrir rascunho.
2. Solicitar eliminação.
3. Confirmar.', 'O rascunho é removido da lista sem eliminar inspeções concluídas.', 1),
  (13, 'CT-013', 'Relatórios', 'Gerar relatório de inspeções por mês', 'FUNCIONAL', 'ALTA', 'Existem inspeções de dois meses distintos.', '1. Abrir Relatórios.
2. Escolher um mês.
3. Gerar relatório.', 'O relatório agrega apenas inspeções do período indicado.', 1),
  (14, 'CT-014', 'Relatórios', 'Exportar relatório em CSV', 'FUNCIONAL', 'MEDIA', 'Relatório previamente gerado.', '1. Abrir relatório.
2. Selecionar Exportar CSV.
3. Abrir o ficheiro.', 'O CSV contém cabeçalhos e linhas coerentes com o relatório.', 1),
  (15, 'CT-015', 'Relatórios', 'Ordenar resultados por data', 'REGRESSAO', 'BAIXA', 'Lista de relatórios com várias datas.', '1. Abrir relatórios.
2. Escolher ordem decrescente por data.
3. Verificar sequência.', 'Os registos aparecem do mais recente para o mais antigo.', 1),
  (16, 'CT-016', 'Relatórios', 'Abrir relatório com vinte mil registos', 'DESEMPENHO', 'MEDIA', 'Conjunto de dados de carga com vinte mil inspeções.', '1. Abrir relatório de carga.
2. Medir tempo de abertura.
3. Comparar com objetivo definido.', 'O relatório é apresentado dentro do tempo máximo acordado.', 1),
  (17, 'CT-017', 'Permissões', 'Impedir operador de aprovar inspeções', 'SEGURANCA', 'ALTA', 'Utilizador com perfil operador, sem privilégio de aprovação.', '1. Iniciar sessão como operador.
2. Abrir inspeção pendente.
3. Procurar aprovação.', 'A operação de aprovação não está autorizada para o operador.', 1),
  (18, 'CT-018', 'Permissões', 'Permitir aprovação a supervisor', 'FUNCIONAL', 'ALTA', 'Utilizador com perfil supervisor e inspeção pendente.', '1. Iniciar sessão como supervisor.
2. Abrir inspeção pendente.
3. Aprovar.', 'A inspeção passa a aprovada e guarda identificador do supervisor.', 1),
  (19, 'CT-019', 'Permissões', 'Registar autor da alteração', 'SEGURANCA', 'MEDIA', 'Inspeção editável e utilizador identificado.', '1. Alterar campo de inspeção.
2. Guardar.
3. Consultar histórico.', 'O histórico identifica utilizador e momento da alteração.', 1),
  (20, 'CT-020', 'Permissões', 'Ocultar ações sem autorização', 'USABILIDADE', 'MEDIA', 'Utilizador com perfil sem permissões administrativas.', '1. Iniciar sessão.
2. Abrir menu de inspeções.
3. Observar as ações disponíveis.', 'Ações proibidas não são apresentadas ao utilizador.', 1),
  (21, 'CT-021', 'Notificações', 'Notificar inspeção pendente', 'FUNCIONAL', 'MEDIA', 'Existe inspeção pendente e destinatário válido.', '1. Marcar inspeção como pendente.
2. Acionar envio de aviso.
3. Consultar notificações.', 'É criada uma notificação para o destinatário correto.', 1),
  (22, 'CT-022', 'Notificações', 'Evitar notificações duplicadas', 'REGRESSAO', 'MEDIA', 'A mesma inspeção pendente já foi notificada.', '1. Acionar envio da notificação.
2. Repetir o evento.
3. Contar notificações.', 'Não são criados avisos duplicados para o mesmo evento.', 1),
  (23, 'CT-023', 'Notificações', 'Assinalar notificação como lida', 'FUNCIONAL', 'BAIXA', 'Existe notificação ainda não lida.', '1. Abrir centro de notificações.
2. Selecionar aviso.
3. Marcar como lido.', 'O estado da notificação muda para lido.', 1),
  (24, 'CT-024', 'Notificações', 'Apresentar aviso de inspeção em atraso', 'FUNCIONAL', 'ALTA', 'Existe inspeção com prazo ultrapassado.', '1. Abrir painel.
2. Consultar alertas de atraso.
3. Abrir inspeção correspondente.', 'A inspeção em atraso é assinalada de forma visível.', 1),
  (25, 'CT-025', 'Interface', 'Validar leitura em ecrã pequeno', 'USABILIDADE', 'MEDIA', 'Página de inspeções acessível num ecrã estreito.', '1. Abrir página num viewport de 390 px.
2. Percorrer campos e botões.
3. Verificar legibilidade.', 'Não há campos inacessíveis nem sobreposição significativa.', 1),
  (26, 'CT-026', 'Interface', 'Navegar para detalhes em dois cliques', 'USABILIDADE', 'BAIXA', 'Utilizador na página inicial do portal.', '1. Abrir menu.
2. Selecionar Inspeções.
3. Abrir um detalhe.', 'O detalhe é alcançado em até dois cliques de navegação.', 1),
  (27, 'CT-027', 'Interface', 'Responder à pesquisa em menos de dois segundos', 'DESEMPENHO', 'ALTA', 'Existem pelo menos mil inspeções de teste.', '1. Pesquisar por código.
2. Medir tempo de resposta em condições definidas.
3. Repetir cinco vezes.', 'A pesquisa responde dentro do limite de dois segundos.', 1),
  (28, 'CT-028', 'Interface', 'Apresentar mensagem de erro compreensível', 'USABILIDADE', 'MEDIA', 'Formulário de inspeção com campo obrigatório.', '1. Abrir nova inspeção.
2. Introduzir um valor inválido.
3. Tentar guardar.', 'Surge mensagem clara indicando o campo e a correção necessária.', 1),
  (29, 'CT-029', 'Interface', 'Conservar filtros ao regressar à lista', 'REGRESSAO', 'MEDIA', 'Filtro de listagem aplicado e registos disponíveis.', '1. Filtrar por estado.
2. Abrir detalhe.
3. Regressar à listagem.', 'O filtro escolhido continua aplicado após regressar.', 1),
  (30, 'CT-030', 'Interface', 'Navegação por teclado nos formulários', 'USABILIDADE', 'MEDIA', 'Formulário de inspeção aberto.', '1. Usar apenas a tecla Tab.
2. Percorrer os campos.
3. Submeter com o teclado.', 'A ordem de foco é lógica e todas as ações são alcançáveis.', 1);


-- PlanoCaso: 240 registos.
INSERT INTO PlanoCaso (idPlano, idCaso, ordem, obrigatorio) VALUES
  (1, 1, 1, 1),
  (1, 2, 2, 1),
  (1, 6, 3, 1),
  (1, 7, 4, 1),
  (1, 9, 5, 1),
  (1, 13, 6, 1),
  (1, 8, 7, 0),
  (1, 15, 8, 0),
  (1, 22, 9, 0),
  (1, 29, 10, 0),
  (1, 20, 11, 0),
  (1, 27, 12, 0),
  (2, 1, 1, 1),
  (2, 2, 2, 1),
  (2, 6, 3, 1),
  (2, 7, 4, 1),
  (2, 9, 5, 1),
  (2, 13, 6, 1),
  (2, 15, 7, 0),
  (2, 22, 8, 0),
  (2, 29, 9, 0),
  (2, 20, 10, 0),
  (2, 27, 11, 0),
  (2, 4, 12, 0),
  (3, 1, 1, 1),
  (3, 2, 2, 1),
  (3, 6, 3, 1),
  (3, 7, 4, 1),
  (3, 9, 5, 1),
  (3, 13, 6, 1),
  (3, 22, 7, 0),
  (3, 29, 8, 0),
  (3, 20, 9, 0),
  (3, 27, 10, 0),
  (3, 4, 11, 0),
  (3, 11, 12, 0),
  (4, 1, 1, 1),
  (4, 2, 2, 1),
  (4, 6, 3, 1),
  (4, 7, 4, 1),
  (4, 9, 5, 1),
  (4, 13, 6, 1),
  (4, 29, 7, 0),
  (4, 20, 8, 0),
  (4, 27, 9, 0),
  (4, 4, 10, 0),
  (4, 11, 11, 0),
  (4, 18, 12, 0),
  (5, 1, 1, 1),
  (5, 2, 2, 1);

INSERT INTO PlanoCaso (idPlano, idCaso, ordem, obrigatorio) VALUES
  (5, 6, 3, 1),
  (5, 7, 4, 1),
  (5, 9, 5, 1),
  (5, 13, 6, 1),
  (5, 20, 7, 0),
  (5, 27, 8, 0),
  (5, 4, 9, 0),
  (5, 11, 10, 0),
  (5, 18, 11, 0),
  (5, 25, 12, 0),
  (6, 1, 1, 1),
  (6, 2, 2, 1),
  (6, 6, 3, 1),
  (6, 7, 4, 1),
  (6, 9, 5, 1),
  (6, 13, 6, 1),
  (6, 20, 7, 0),
  (6, 27, 8, 0),
  (6, 4, 9, 0),
  (6, 11, 10, 0),
  (6, 18, 11, 0),
  (6, 25, 12, 0),
  (7, 1, 1, 1),
  (7, 2, 2, 1),
  (7, 6, 3, 1),
  (7, 7, 4, 1),
  (7, 9, 5, 1),
  (7, 13, 6, 1),
  (7, 20, 7, 0),
  (7, 27, 8, 0),
  (7, 4, 9, 0),
  (7, 11, 10, 0),
  (7, 18, 11, 0),
  (7, 25, 12, 0),
  (8, 1, 1, 1),
  (8, 2, 2, 1),
  (8, 6, 3, 1),
  (8, 7, 4, 1),
  (8, 9, 5, 1),
  (8, 13, 6, 1),
  (8, 27, 7, 0),
  (8, 4, 8, 0),
  (8, 11, 9, 0),
  (8, 18, 10, 0),
  (8, 25, 11, 0),
  (8, 16, 12, 0),
  (9, 1, 1, 1),
  (9, 2, 2, 1),
  (9, 6, 3, 1),
  (9, 7, 4, 1);

INSERT INTO PlanoCaso (idPlano, idCaso, ordem, obrigatorio) VALUES
  (9, 9, 5, 1),
  (9, 13, 6, 1),
  (9, 4, 7, 0),
  (9, 11, 8, 0),
  (9, 18, 9, 0),
  (9, 25, 10, 0),
  (9, 16, 11, 0),
  (9, 23, 12, 0),
  (10, 1, 1, 1),
  (10, 2, 2, 1),
  (10, 6, 3, 1),
  (10, 7, 4, 1),
  (10, 9, 5, 1),
  (10, 13, 6, 1),
  (10, 11, 7, 0),
  (10, 18, 8, 0),
  (10, 25, 9, 0),
  (10, 16, 10, 0),
  (10, 23, 11, 0),
  (10, 30, 12, 0),
  (11, 1, 1, 1),
  (11, 2, 2, 1),
  (11, 6, 3, 1),
  (11, 7, 4, 1),
  (11, 9, 5, 1),
  (11, 13, 6, 1),
  (11, 18, 7, 0),
  (11, 25, 8, 0),
  (11, 16, 9, 0),
  (11, 23, 10, 0),
  (11, 30, 11, 0),
  (11, 14, 12, 0),
  (12, 1, 1, 1),
  (12, 2, 2, 1),
  (12, 6, 3, 1),
  (12, 7, 4, 1),
  (12, 9, 5, 1),
  (12, 13, 6, 1),
  (12, 25, 7, 0),
  (12, 16, 8, 0),
  (12, 23, 9, 0),
  (12, 30, 10, 0),
  (12, 14, 11, 0),
  (12, 21, 12, 0),
  (13, 1, 1, 1),
  (13, 2, 2, 1),
  (13, 6, 3, 1),
  (13, 7, 4, 1),
  (13, 9, 5, 1),
  (13, 13, 6, 1);

INSERT INTO PlanoCaso (idPlano, idCaso, ordem, obrigatorio) VALUES
  (13, 16, 7, 0),
  (13, 23, 8, 0),
  (13, 30, 9, 0),
  (13, 14, 10, 0),
  (13, 21, 11, 0),
  (13, 28, 12, 0),
  (14, 1, 1, 1),
  (14, 2, 2, 1),
  (14, 6, 3, 1),
  (14, 7, 4, 1),
  (14, 9, 5, 1),
  (14, 13, 6, 1),
  (14, 16, 7, 0),
  (14, 23, 8, 0),
  (14, 30, 9, 0),
  (14, 14, 10, 0),
  (14, 21, 11, 0),
  (14, 28, 12, 0),
  (15, 1, 1, 1),
  (15, 2, 2, 1),
  (15, 6, 3, 1),
  (15, 7, 4, 1),
  (15, 9, 5, 1),
  (15, 13, 6, 1),
  (15, 16, 7, 0),
  (15, 23, 8, 0),
  (15, 30, 9, 0),
  (15, 14, 10, 0),
  (15, 21, 11, 0),
  (15, 28, 12, 0),
  (16, 1, 1, 1),
  (16, 2, 2, 1),
  (16, 6, 3, 1),
  (16, 7, 4, 1),
  (16, 9, 5, 1),
  (16, 13, 6, 1),
  (16, 23, 7, 0),
  (16, 30, 8, 0),
  (16, 14, 9, 0),
  (16, 21, 10, 0),
  (16, 28, 11, 0),
  (16, 5, 12, 0),
  (17, 1, 1, 1),
  (17, 2, 2, 1),
  (17, 6, 3, 1),
  (17, 7, 4, 1),
  (17, 9, 5, 1),
  (17, 13, 6, 1),
  (17, 30, 7, 0),
  (17, 14, 8, 0);

INSERT INTO PlanoCaso (idPlano, idCaso, ordem, obrigatorio) VALUES
  (17, 21, 9, 0),
  (17, 28, 10, 0),
  (17, 5, 11, 0),
  (17, 12, 12, 0),
  (18, 1, 1, 1),
  (18, 2, 2, 1),
  (18, 6, 3, 1),
  (18, 7, 4, 1),
  (18, 9, 5, 1),
  (18, 13, 6, 1),
  (18, 14, 7, 0),
  (18, 21, 8, 0),
  (18, 28, 9, 0),
  (18, 5, 10, 0),
  (18, 12, 11, 0),
  (18, 19, 12, 0),
  (19, 1, 1, 1),
  (19, 2, 2, 1),
  (19, 6, 3, 1),
  (19, 7, 4, 1),
  (19, 9, 5, 1),
  (19, 13, 6, 1),
  (19, 14, 7, 0),
  (19, 21, 8, 0),
  (19, 28, 9, 0),
  (19, 5, 10, 0),
  (19, 12, 11, 0),
  (19, 19, 12, 0),
  (20, 1, 1, 1),
  (20, 2, 2, 1),
  (20, 6, 3, 1),
  (20, 7, 4, 1),
  (20, 9, 5, 1),
  (20, 13, 6, 1),
  (20, 21, 7, 0),
  (20, 28, 8, 0),
  (20, 5, 9, 0),
  (20, 12, 10, 0),
  (20, 19, 11, 0),
  (20, 26, 12, 0);


-- ExecucaoTeste: 240 registos.
INSERT INTO ExecucaoTeste (idExecucao, idPlano, idCaso, dataExecucao, executadoPor, resultado, observado, duracaoSegundos) VALUES
  (1, 1, 1, '2025-01-10 10:07:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 52),
  (2, 1, 2, '2025-01-11 11:14:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 69),
  (3, 1, 6, '2025-01-09 12:21:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 86),
  (4, 1, 7, '2025-01-10 13:28:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 103),
  (5, 1, 9, '2025-01-11 14:35:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 120),
  (6, 1, 13, '2025-01-09 15:42:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 137),
  (7, 1, 8, '2025-01-10 09:49:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 154),
  (8, 1, 15, '2025-01-11 10:56:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 171),
  (9, 1, 22, '2025-01-09 11:03:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 188),
  (10, 1, 29, '2025-01-10 12:10:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 205),
  (11, 1, 20, '2025-01-11 13:17:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 222),
  (12, 1, 27, '2025-01-09 14:24:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 239),
  (13, 2, 1, '2025-02-10 15:31:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 256),
  (14, 2, 2, '2025-02-11 09:38:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 273),
  (15, 2, 6, '2025-02-09 10:45:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 40),
  (16, 2, 7, '2025-02-10 11:52:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 57),
  (17, 2, 9, '2025-02-11 12:59:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 74),
  (18, 2, 13, '2025-02-09 13:06:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 91),
  (19, 2, 15, '2025-02-10 14:13:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 108),
  (20, 2, 22, '2025-02-11 15:20:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 125),
  (21, 2, 29, '2025-02-09 09:27:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 142),
  (22, 2, 20, '2025-02-10 10:34:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 159),
  (23, 2, 27, '2025-02-11 11:41:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 176),
  (24, 2, 4, '2025-02-09 12:48:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 193),
  (25, 3, 1, '2025-03-10 13:55:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 210),
  (26, 3, 2, '2025-03-11 14:02:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 227),
  (27, 3, 6, '2025-03-09 15:09:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 244),
  (28, 3, 7, '2025-03-10 09:16:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 261),
  (29, 3, 9, '2025-03-11 10:23:00', 'Rui Sousa', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 278),
  (30, 3, 13, '2025-03-09 11:30:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 45),
  (31, 3, 22, '2025-03-10 12:37:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 62),
  (32, 3, 29, '2025-03-11 13:44:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 79),
  (33, 3, 20, '2025-03-09 14:51:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 96),
  (34, 3, 27, '2025-03-10 15:58:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 113),
  (35, 3, 4, '2025-03-11 09:05:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 130),
  (36, 3, 11, '2025-03-09 10:12:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 147),
  (37, 4, 1, '2025-04-10 11:19:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 164),
  (38, 4, 2, '2025-04-11 12:26:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 181),
  (39, 4, 6, '2025-04-09 13:33:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 198),
  (40, 4, 7, '2025-04-10 14:40:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 215),
  (41, 4, 9, '2025-04-11 15:47:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 232),
  (42, 4, 13, '2025-04-09 09:54:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 249),
  (43, 4, 29, '2025-04-10 10:01:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 266),
  (44, 4, 20, '2025-04-11 11:08:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 283),
  (45, 4, 27, '2025-04-09 12:15:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 50),
  (46, 4, 4, '2025-04-10 13:22:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 67),
  (47, 4, 11, '2025-04-11 14:29:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 84),
  (48, 4, 18, '2025-04-09 15:36:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 101),
  (49, 5, 1, '2025-05-10 09:43:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 118),
  (50, 5, 2, '2025-05-11 10:50:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 135);

INSERT INTO ExecucaoTeste (idExecucao, idPlano, idCaso, dataExecucao, executadoPor, resultado, observado, duracaoSegundos) VALUES
  (51, 5, 6, '2025-05-09 11:57:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 152),
  (52, 5, 7, '2025-05-10 12:04:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 169),
  (53, 5, 9, '2025-05-11 13:11:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 186),
  (54, 5, 13, '2025-05-09 14:18:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 203),
  (55, 5, 20, '2025-05-10 15:25:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 220),
  (56, 5, 27, '2025-05-11 09:32:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 237),
  (57, 5, 4, '2025-05-09 10:39:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 254),
  (58, 5, 11, '2025-05-10 11:46:00', 'Mariana Torres', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 271),
  (59, 5, 18, '2025-05-11 12:53:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 38),
  (60, 5, 25, '2025-05-09 13:00:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 55),
  (61, 6, 1, '2025-06-10 14:07:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 72),
  (62, 6, 2, '2025-06-11 15:14:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 89),
  (63, 6, 6, '2025-06-09 09:21:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 106),
  (64, 6, 7, '2025-06-10 10:28:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 123),
  (65, 6, 9, '2025-06-11 11:35:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 140),
  (66, 6, 13, '2025-06-09 12:42:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 157),
  (67, 6, 20, '2025-06-10 13:49:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 174),
  (68, 6, 27, '2025-06-11 14:56:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 191),
  (69, 6, 4, '2025-06-09 15:03:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 208),
  (70, 6, 11, '2025-06-10 09:10:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 225),
  (71, 6, 18, '2025-06-11 10:17:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 242),
  (72, 6, 25, '2025-06-09 11:24:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 259),
  (73, 7, 1, '2025-07-10 12:31:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 276),
  (74, 7, 2, '2025-07-11 13:38:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 43),
  (75, 7, 6, '2025-07-09 14:45:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 60),
  (76, 7, 7, '2025-07-10 15:52:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 77),
  (77, 7, 9, '2025-07-11 09:59:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 94),
  (78, 7, 13, '2025-07-09 10:06:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 111),
  (79, 7, 20, '2025-07-10 11:13:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 128),
  (80, 7, 27, '2025-07-11 12:20:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 145),
  (81, 7, 4, '2025-07-09 13:27:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 162),
  (82, 7, 11, '2025-07-10 14:34:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 179),
  (83, 7, 18, '2025-07-11 15:41:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 196),
  (84, 7, 25, '2025-07-09 09:48:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 213),
  (85, 8, 1, '2025-08-10 10:55:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 230),
  (86, 8, 2, '2025-08-11 11:02:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 247),
  (87, 8, 6, '2025-08-09 12:09:00', 'Pedro Costa', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 264),
  (88, 8, 7, '2025-08-10 13:16:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 281),
  (89, 8, 9, '2025-08-11 14:23:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 48),
  (90, 8, 13, '2025-08-09 15:30:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 65),
  (91, 8, 27, '2025-08-10 09:37:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 82),
  (92, 8, 4, '2025-08-11 10:44:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 99),
  (93, 8, 11, '2025-08-09 11:51:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 116),
  (94, 8, 18, '2025-08-10 12:58:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 133),
  (95, 8, 25, '2025-08-11 13:05:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 150),
  (96, 8, 16, '2025-08-09 14:12:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 167),
  (97, 9, 1, '2025-09-10 15:19:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 184),
  (98, 9, 2, '2025-09-11 09:26:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 201),
  (99, 9, 6, '2025-09-09 10:33:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 218),
  (100, 9, 7, '2025-09-10 11:40:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 235);

INSERT INTO ExecucaoTeste (idExecucao, idPlano, idCaso, dataExecucao, executadoPor, resultado, observado, duracaoSegundos) VALUES
  (101, 9, 9, '2025-09-11 12:47:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 252),
  (102, 9, 13, '2025-09-09 13:54:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 269),
  (103, 9, 4, '2025-09-10 14:01:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 36),
  (104, 9, 11, '2025-09-11 15:08:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 53),
  (105, 9, 18, '2025-09-09 09:15:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 70),
  (106, 9, 25, '2025-09-10 10:22:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 87),
  (107, 9, 16, '2025-09-11 11:29:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 104),
  (108, 9, 23, '2025-09-09 12:36:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 121),
  (109, 10, 1, '2025-10-10 13:43:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 138),
  (110, 10, 2, '2025-10-11 14:50:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 155),
  (111, 10, 6, '2025-10-09 15:57:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 172),
  (112, 10, 7, '2025-10-10 09:04:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 189),
  (113, 10, 9, '2025-10-11 10:11:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 206),
  (114, 10, 13, '2025-10-09 11:18:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 223),
  (115, 10, 11, '2025-10-10 12:25:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 240),
  (116, 10, 18, '2025-10-11 13:32:00', 'Carla Lima', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 257),
  (117, 10, 25, '2025-10-09 14:39:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 274),
  (118, 10, 16, '2025-10-10 15:46:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 41),
  (119, 10, 23, '2025-10-11 09:53:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 58),
  (120, 10, 30, '2025-10-09 10:00:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 75),
  (121, 11, 1, '2025-11-10 11:07:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 92),
  (122, 11, 2, '2025-11-11 12:14:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 109),
  (123, 11, 6, '2025-11-09 13:21:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 126),
  (124, 11, 7, '2025-11-10 14:28:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 143),
  (125, 11, 9, '2025-11-11 15:35:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 160),
  (126, 11, 13, '2025-11-09 09:42:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 177),
  (127, 11, 18, '2025-11-10 10:49:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 194),
  (128, 11, 25, '2025-11-11 11:56:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 211),
  (129, 11, 16, '2025-11-09 12:03:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 228),
  (130, 11, 23, '2025-11-10 13:10:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 245),
  (131, 11, 30, '2025-11-11 14:17:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 262),
  (132, 11, 14, '2025-11-09 15:24:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 279),
  (133, 12, 1, '2025-12-10 09:31:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 46),
  (134, 12, 2, '2025-12-11 10:38:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 63),
  (135, 12, 6, '2025-12-09 11:45:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 80),
  (136, 12, 7, '2025-12-10 12:52:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 97),
  (137, 12, 9, '2025-12-11 13:59:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 114),
  (138, 12, 13, '2025-12-09 14:06:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 131),
  (139, 12, 25, '2025-12-10 15:13:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 148),
  (140, 12, 16, '2025-12-11 09:20:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 165),
  (141, 12, 23, '2025-12-09 10:27:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 182),
  (142, 12, 30, '2025-12-10 11:34:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 199),
  (143, 12, 14, '2025-12-11 12:41:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 216),
  (144, 12, 21, '2025-12-09 13:48:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 233),
  (145, 13, 1, '2026-01-10 14:55:00', 'Rui Sousa', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 250),
  (146, 13, 2, '2026-01-11 15:02:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 267),
  (147, 13, 6, '2026-01-09 09:09:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 284),
  (148, 13, 7, '2026-01-10 10:16:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 51),
  (149, 13, 9, '2026-01-11 11:23:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 68),
  (150, 13, 13, '2026-01-09 12:30:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 85);

INSERT INTO ExecucaoTeste (idExecucao, idPlano, idCaso, dataExecucao, executadoPor, resultado, observado, duracaoSegundos) VALUES
  (151, 13, 16, '2026-01-10 13:37:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 102),
  (152, 13, 23, '2026-01-11 14:44:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 119),
  (153, 13, 30, '2026-01-09 15:51:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 136),
  (154, 13, 14, '2026-01-10 09:58:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 153),
  (155, 13, 21, '2026-01-11 10:05:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 170),
  (156, 13, 28, '2026-01-09 11:12:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 187),
  (157, 14, 1, '2026-02-10 12:19:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 204),
  (158, 14, 2, '2026-02-11 13:26:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 221),
  (159, 14, 6, '2026-02-09 14:33:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 238),
  (160, 14, 7, '2026-02-10 15:40:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 255),
  (161, 14, 9, '2026-02-11 09:47:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 272),
  (162, 14, 13, '2026-02-09 10:54:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 39),
  (163, 14, 16, '2026-02-10 11:01:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 56),
  (164, 14, 23, '2026-02-11 12:08:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 73),
  (165, 14, 30, '2026-02-09 13:15:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 90),
  (166, 14, 14, '2026-02-10 14:22:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 107),
  (167, 14, 21, '2026-02-11 15:29:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 124),
  (168, 14, 28, '2026-02-09 09:36:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 141),
  (169, 15, 1, '2026-03-10 10:43:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 158),
  (170, 15, 2, '2026-03-11 11:50:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 175),
  (171, 15, 6, '2026-03-09 12:57:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 192),
  (172, 15, 7, '2026-03-10 13:04:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 209),
  (173, 15, 9, '2026-03-11 14:11:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 226),
  (174, 15, 13, '2026-03-09 15:18:00', 'Mariana Torres', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 243),
  (175, 15, 16, '2026-03-10 09:25:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 260),
  (176, 15, 23, '2026-03-11 10:32:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 277),
  (177, 15, 30, '2026-03-09 11:39:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 44),
  (178, 15, 14, '2026-03-10 12:46:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 61),
  (179, 15, 21, '2026-03-11 13:53:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 78),
  (180, 15, 28, '2026-03-09 14:00:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 95),
  (181, 16, 1, '2026-04-10 15:07:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 112),
  (182, 16, 2, '2026-04-11 09:14:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 129),
  (183, 16, 6, '2026-04-09 10:21:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 146),
  (184, 16, 7, '2026-04-10 11:28:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 163),
  (185, 16, 9, '2026-04-11 12:35:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 180),
  (186, 16, 13, '2026-04-09 13:42:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 197),
  (187, 16, 23, '2026-04-10 14:49:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 214),
  (188, 16, 30, '2026-04-11 15:56:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 231),
  (189, 16, 14, '2026-04-09 09:03:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 248),
  (190, 16, 21, '2026-04-10 10:10:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 265),
  (191, 16, 28, '2026-04-11 11:17:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 282),
  (192, 16, 5, '2026-04-09 12:24:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 49),
  (193, 17, 1, '2026-05-10 13:31:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 66),
  (194, 17, 2, '2026-05-11 14:38:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 83),
  (195, 17, 6, '2026-05-09 15:45:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 100),
  (196, 17, 7, '2026-05-10 09:52:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 117),
  (197, 17, 9, '2026-05-11 10:59:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 134),
  (198, 17, 13, '2026-05-09 11:06:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 151),
  (199, 17, 30, '2026-05-10 12:13:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 168),
  (200, 17, 14, '2026-05-11 13:20:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 185);

INSERT INTO ExecucaoTeste (idExecucao, idPlano, idCaso, dataExecucao, executadoPor, resultado, observado, duracaoSegundos) VALUES
  (201, 17, 21, '2026-05-09 14:27:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 202),
  (202, 17, 28, '2026-05-10 15:34:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 219),
  (203, 17, 5, '2026-05-11 09:41:00', 'Pedro Costa', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 236),
  (204, 17, 12, '2026-05-09 10:48:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 253),
  (205, 18, 1, '2026-06-10 11:55:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 270),
  (206, 18, 2, '2026-06-11 12:02:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 37),
  (207, 18, 6, '2026-06-09 13:09:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 54),
  (208, 18, 7, '2026-06-10 14:16:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 71),
  (209, 18, 9, '2026-06-11 15:23:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 88),
  (210, 18, 13, '2026-06-09 09:30:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 105),
  (211, 18, 14, '2026-06-10 10:37:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 122),
  (212, 18, 21, '2026-06-11 11:44:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 139),
  (213, 18, 28, '2026-06-09 12:51:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 156),
  (214, 18, 5, '2026-06-10 13:58:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 173),
  (215, 18, 12, '2026-06-11 14:05:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 190),
  (216, 18, 19, '2026-06-09 15:12:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 207),
  (217, 19, 1, '2026-07-10 09:19:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 224),
  (218, 19, 2, '2026-07-11 10:26:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 241),
  (219, 19, 6, '2026-07-09 11:33:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 258),
  (220, 19, 7, '2026-07-10 12:40:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 275),
  (221, 19, 9, '2026-07-11 13:47:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 42),
  (222, 19, 13, '2026-07-09 14:54:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 59),
  (223, 19, 14, '2026-07-10 15:01:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 76),
  (224, 19, 21, '2026-07-11 09:08:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 93),
  (225, 19, 28, '2026-07-09 10:15:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 110),
  (226, 19, 5, '2026-07-10 11:22:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 127),
  (227, 19, 12, '2026-07-11 12:29:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 144),
  (228, 19, 19, '2026-07-09 13:36:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 161),
  (229, 20, 1, '2026-08-10 14:43:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 178),
  (230, 20, 2, '2026-08-11 15:50:00', 'Mariana Torres', 'REPROVADO', 'Falha identificada e documentada.', 195),
  (231, 20, 6, '2026-08-09 09:57:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 212),
  (232, 20, 7, '2026-08-10 10:04:00', 'Carla Lima', 'BLOQUEADO', 'Ambiente indisponível para completar o teste.', 229),
  (233, 20, 9, '2026-08-11 11:11:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 246),
  (234, 20, 13, '2026-08-09 12:18:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 263),
  (235, 20, 21, '2026-08-10 13:25:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 280),
  (236, 20, 28, '2026-08-11 14:32:00', 'Carla Lima', 'APROVADO', 'Resultado conforme o esperado.', 47),
  (237, 20, 5, '2026-08-09 15:39:00', 'Rui Sousa', 'APROVADO', 'Resultado conforme o esperado.', 64),
  (238, 20, 12, '2026-08-10 09:46:00', 'Mariana Torres', 'APROVADO', 'Resultado conforme o esperado.', 81),
  (239, 20, 19, '2026-08-11 10:53:00', 'Pedro Costa', 'APROVADO', 'Resultado conforme o esperado.', 98),
  (240, 20, 26, '2026-08-09 11:00:00', 'Carla Lima', 'REPROVADO', 'Falha identificada e documentada.', 115);


-- Defeito: 20 registos.
INSERT INTO Defeito (idDefeito, idExecucao, codigo, titulo, gravidade, estado, dataAbertura, descricao) VALUES
  (1, 10, 'DF-001', 'Desvio verificado na execução 010', 'MEDIA', 'EM_CORRECAO', '2025-01-10', 'Durante a execução do caso CT-029, o comportamento observado diferiu do resultado esperado.'),
  (2, 20, 'DF-002', 'Desvio verificado na execução 020', 'ALTA', 'RESOLVIDO', '2025-02-11', 'Durante a execução do caso CT-022, o comportamento observado diferiu do resultado esperado.'),
  (3, 30, 'DF-003', 'Desvio verificado na execução 030', 'CRITICA', 'ABERTO', '2025-03-09', 'Durante a execução do caso CT-013, o comportamento observado diferiu do resultado esperado.'),
  (4, 40, 'DF-004', 'Desvio verificado na execução 040', 'BAIXA', 'EM_CORRECAO', '2025-04-10', 'Durante a execução do caso CT-007, o comportamento observado diferiu do resultado esperado.'),
  (5, 50, 'DF-005', 'Desvio verificado na execução 050', 'MEDIA', 'RESOLVIDO', '2025-05-11', 'Durante a execução do caso CT-002, o comportamento observado diferiu do resultado esperado.'),
  (6, 60, 'DF-006', 'Desvio verificado na execução 060', 'ALTA', 'ABERTO', '2025-05-09', 'Durante a execução do caso CT-025, o comportamento observado diferiu do resultado esperado.'),
  (7, 70, 'DF-007', 'Desvio verificado na execução 070', 'CRITICA', 'EM_CORRECAO', '2025-06-10', 'Durante a execução do caso CT-011, o comportamento observado diferiu do resultado esperado.'),
  (8, 80, 'DF-008', 'Desvio verificado na execução 080', 'BAIXA', 'RESOLVIDO', '2025-07-11', 'Durante a execução do caso CT-027, o comportamento observado diferiu do resultado esperado.'),
  (9, 90, 'DF-009', 'Desvio verificado na execução 090', 'MEDIA', 'ABERTO', '2025-08-09', 'Durante a execução do caso CT-013, o comportamento observado diferiu do resultado esperado.'),
  (10, 100, 'DF-010', 'Desvio verificado na execução 100', 'ALTA', 'EM_CORRECAO', '2025-09-10', 'Durante a execução do caso CT-007, o comportamento observado diferiu do resultado esperado.'),
  (11, 110, 'DF-011', 'Desvio verificado na execução 110', 'CRITICA', 'RESOLVIDO', '2025-10-11', 'Durante a execução do caso CT-002, o comportamento observado diferiu do resultado esperado.'),
  (12, 120, 'DF-012', 'Desvio verificado na execução 120', 'BAIXA', 'ABERTO', '2025-10-09', 'Durante a execução do caso CT-030, o comportamento observado diferiu do resultado esperado.'),
  (13, 130, 'DF-013', 'Desvio verificado na execução 130', 'MEDIA', 'EM_CORRECAO', '2025-11-10', 'Durante a execução do caso CT-023, o comportamento observado diferiu do resultado esperado.'),
  (14, 140, 'DF-014', 'Desvio verificado na execução 140', 'ALTA', 'RESOLVIDO', '2025-12-11', 'Durante a execução do caso CT-016, o comportamento observado diferiu do resultado esperado.'),
  (15, 150, 'DF-015', 'Desvio verificado na execução 150', 'CRITICA', 'ABERTO', '2026-01-09', 'Durante a execução do caso CT-013, o comportamento observado diferiu do resultado esperado.'),
  (16, 160, 'DF-016', 'Desvio verificado na execução 160', 'BAIXA', 'EM_CORRECAO', '2026-02-10', 'Durante a execução do caso CT-007, o comportamento observado diferiu do resultado esperado.'),
  (17, 170, 'DF-017', 'Desvio verificado na execução 170', 'MEDIA', 'RESOLVIDO', '2026-03-11', 'Durante a execução do caso CT-002, o comportamento observado diferiu do resultado esperado.'),
  (18, 180, 'DF-018', 'Desvio verificado na execução 180', 'ALTA', 'ABERTO', '2026-03-09', 'Durante a execução do caso CT-028, o comportamento observado diferiu do resultado esperado.'),
  (19, 190, 'DF-019', 'Desvio verificado na execução 190', 'CRITICA', 'EM_CORRECAO', '2026-04-10', 'Durante a execução do caso CT-021, o comportamento observado diferiu do resultado esperado.'),
  (20, 200, 'DF-020', 'Desvio verificado na execução 200', 'BAIXA', 'RESOLVIDO', '2026-05-11', 'Durante a execução do caso CT-014, o comportamento observado diferiu do resultado esperado.');


-- Requisito: 30 registos.
INSERT INTO Requisito (idRequisito, codigo, modulo, descricao, criticidade, estado) VALUES
  (1, 'RQ-001', 'Autenticação', 'Autenticação: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (2, 'RQ-002', 'Autenticação', 'Autenticação: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (3, 'RQ-003', 'Autenticação', 'Autenticação: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (4, 'RQ-004', 'Autenticação', 'Autenticação: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (5, 'RQ-005', 'Autenticação', 'Autenticação: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO'),
  (6, 'RQ-006', 'Inspeções', 'Inspeções: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (7, 'RQ-007', 'Inspeções', 'Inspeções: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (8, 'RQ-008', 'Inspeções', 'Inspeções: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (9, 'RQ-009', 'Inspeções', 'Inspeções: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (10, 'RQ-010', 'Inspeções', 'Inspeções: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO'),
  (11, 'RQ-011', 'Relatórios', 'Relatórios: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (12, 'RQ-012', 'Relatórios', 'Relatórios: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (13, 'RQ-013', 'Relatórios', 'Relatórios: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (14, 'RQ-014', 'Relatórios', 'Relatórios: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (15, 'RQ-015', 'Relatórios', 'Relatórios: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO'),
  (16, 'RQ-016', 'Permissões', 'Permissões: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (17, 'RQ-017', 'Permissões', 'Permissões: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (18, 'RQ-018', 'Permissões', 'Permissões: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (19, 'RQ-019', 'Permissões', 'Permissões: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (20, 'RQ-020', 'Permissões', 'Permissões: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO'),
  (21, 'RQ-021', 'Notificações', 'Notificações: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (22, 'RQ-022', 'Notificações', 'Notificações: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (23, 'RQ-023', 'Notificações', 'Notificações: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (24, 'RQ-024', 'Notificações', 'Notificações: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (25, 'RQ-025', 'Notificações', 'Notificações: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO'),
  (26, 'RQ-026', 'Interface', 'Interface: permitir a execução da operação principal do módulo.', 'ALTA', 'ATIVO'),
  (27, 'RQ-027', 'Interface', 'Interface: validar os dados obrigatórios antes de gravar.', 'ALTA', 'ATIVO'),
  (28, 'RQ-028', 'Interface', 'Interface: apresentar mensagens compreensíveis em caso de falha.', 'MEDIA', 'ATIVO'),
  (29, 'RQ-029', 'Interface', 'Interface: garantir acesso apenas aos perfis autorizados.', 'ALTA', 'ATIVO'),
  (30, 'RQ-030', 'Interface', 'Interface: registar corretamente o resultado da operação.', 'MEDIA', 'ATIVO');


-- CasoRequisito: 60 registos.
INSERT INTO CasoRequisito (idRequisito, idCaso, cobertura) VALUES
  (2, 1, 'DIRETA'),
  (4, 1, 'PARCIAL'),
  (3, 2, 'DIRETA'),
  (5, 2, 'PARCIAL'),
  (4, 3, 'DIRETA'),
  (1, 3, 'PARCIAL'),
  (5, 4, 'DIRETA'),
  (2, 4, 'PARCIAL'),
  (1, 5, 'DIRETA'),
  (3, 5, 'PARCIAL'),
  (7, 6, 'DIRETA'),
  (9, 6, 'PARCIAL'),
  (8, 7, 'DIRETA'),
  (10, 7, 'PARCIAL'),
  (9, 8, 'DIRETA'),
  (6, 8, 'PARCIAL'),
  (10, 9, 'DIRETA'),
  (7, 9, 'PARCIAL'),
  (6, 10, 'DIRETA'),
  (8, 10, 'PARCIAL'),
  (7, 11, 'DIRETA'),
  (9, 11, 'PARCIAL'),
  (8, 12, 'DIRETA'),
  (10, 12, 'PARCIAL'),
  (14, 13, 'DIRETA'),
  (11, 13, 'PARCIAL'),
  (15, 14, 'DIRETA'),
  (12, 14, 'PARCIAL'),
  (11, 15, 'DIRETA'),
  (13, 15, 'PARCIAL'),
  (12, 16, 'DIRETA'),
  (14, 16, 'PARCIAL'),
  (18, 17, 'DIRETA'),
  (20, 17, 'PARCIAL'),
  (19, 18, 'DIRETA'),
  (16, 18, 'PARCIAL'),
  (20, 19, 'DIRETA'),
  (17, 19, 'PARCIAL'),
  (16, 20, 'DIRETA'),
  (18, 20, 'PARCIAL'),
  (22, 21, 'DIRETA'),
  (24, 21, 'PARCIAL'),
  (23, 22, 'DIRETA'),
  (25, 22, 'PARCIAL'),
  (24, 23, 'DIRETA'),
  (21, 23, 'PARCIAL'),
  (25, 24, 'DIRETA'),
  (22, 24, 'PARCIAL'),
  (26, 25, 'DIRETA'),
  (28, 25, 'PARCIAL');

INSERT INTO CasoRequisito (idRequisito, idCaso, cobertura) VALUES
  (27, 26, 'DIRETA'),
  (29, 26, 'PARCIAL'),
  (28, 27, 'DIRETA'),
  (30, 27, 'PARCIAL'),
  (29, 28, 'DIRETA'),
  (26, 28, 'PARCIAL'),
  (30, 29, 'DIRETA'),
  (27, 29, 'PARCIAL'),
  (26, 30, 'DIRETA'),
  (28, 30, 'PARCIAL');


USE iesi_e3_casos_teste;
DROP PROCEDURE IF EXISTS sp_ResumoPorVersao;
DROP PROCEDURE IF EXISTS sp_CasosDeUmPlano;
DROP PROCEDURE IF EXISTS sp_DefeitosPendentes;
DROP PROCEDURE IF EXISTS sp_TaxaPorTipo;
DELIMITER $$
CREATE PROCEDURE sp_ResumoPorVersao(IN pNumero VARCHAR(20))
BEGIN
  SELECT v.numero AS versao, COUNT(e.idExecucao) AS total,
    COALESCE(SUM(e.resultado='APROVADO'),0) AS aprovados,
    COALESCE(SUM(e.resultado='REPROVADO'),0) AS reprovados,
    COALESCE(SUM(e.resultado='BLOQUEADO'),0) AS bloqueados,
    ROUND(100.0*COALESCE(SUM(e.resultado='APROVADO'),0)/NULLIF(COUNT(e.idExecucao),0),1) AS taxa_aprovacao
  FROM Versao v LEFT JOIN PlanoTeste p ON p.idVersao=v.idVersao
  LEFT JOIN ExecucaoTeste e ON e.idPlano=p.idPlano
  WHERE v.numero=pNumero GROUP BY v.idVersao,v.numero;
END$$
CREATE PROCEDURE sp_CasosDeUmPlano(IN pIdPlano INT)
BEGIN
  SELECT p.codigo AS plano,c.codigo AS caso,c.titulo,c.tipo,c.prioridade,pc.ordem
  FROM PlanoCaso pc JOIN PlanoTeste p ON p.idPlano=pc.idPlano
  JOIN CasoTeste c ON c.idCaso=pc.idCaso WHERE pc.idPlano=pIdPlano ORDER BY pc.ordem;
END$$
CREATE PROCEDURE sp_DefeitosPendentes()
BEGIN
  SELECT d.codigo,d.titulo,d.gravidade,d.estado,c.codigo AS caso,v.numero AS versao
  FROM Defeito d JOIN ExecucaoTeste e ON e.idExecucao=d.idExecucao
  JOIN CasoTeste c ON c.idCaso=e.idCaso JOIN PlanoTeste p ON p.idPlano=e.idPlano
  JOIN Versao v ON v.idVersao=p.idVersao WHERE d.estado<>'RESOLVIDO'
  ORDER BY d.dataAbertura DESC;
END$$
CREATE PROCEDURE sp_TaxaPorTipo(IN pNumero VARCHAR(20))
BEGIN
  SELECT c.tipo,COUNT(*) AS execucoes,SUM(e.resultado='APROVADO') AS aprovados,
  ROUND(100.0*SUM(e.resultado='APROVADO')/COUNT(*),1) AS taxa_aprovacao
  FROM ExecucaoTeste e JOIN CasoTeste c ON c.idCaso=e.idCaso
  JOIN PlanoTeste p ON p.idPlano=e.idPlano JOIN Versao v ON v.idVersao=p.idVersao
  WHERE v.numero=pNumero GROUP BY c.tipo ORDER BY c.tipo;
END$$
DELIMITER ;
-- Exemplos:
-- CALL sp_ResumoPorVersao('1.0.0');
-- CALL sp_CasosDeUmPlano(1);
-- CALL sp_DefeitosPendentes();
-- CALL sp_TaxaPorTipo('2.9.0');

DROP PROCEDURE IF EXISTS sp_CoberturaRequisitos;
DROP PROCEDURE IF EXISTS sp_TaxasPorVersao;
DELIMITER $$
CREATE PROCEDURE sp_CoberturaRequisitos(IN pModulo VARCHAR(50))
BEGIN
 SELECT r.codigo,r.descricao,COUNT(cr.idCaso) AS casos_associados
 FROM Requisito r LEFT JOIN CasoRequisito cr ON cr.idRequisito=r.idRequisito
 WHERE pModulo IS NULL OR r.modulo=pModulo GROUP BY r.idRequisito,r.codigo,r.descricao
 ORDER BY r.codigo;
END$$
CREATE PROCEDURE sp_TaxasPorVersao()
BEGIN
 SELECT v.numero,COUNT(e.idExecucao) execucoes,
 SUM(e.resultado='APROVADO') aprovadas,
 ROUND(100.0*SUM(e.resultado='APROVADO')/NULLIF(COUNT(e.idExecucao),0),1) taxa_pct
 FROM Versao v JOIN PlanoTeste p ON p.idVersao=v.idVersao
 JOIN ExecucaoTeste e ON e.idPlano=p.idPlano
 GROUP BY v.idVersao,v.numero ORDER BY v.idVersao;
END$$
DELIMITER ;
-- CALL sp_CoberturaRequisitos(NULL);
-- CALL sp_CoberturaRequisitos('Inspeções');
-- CALL sp_TaxasPorVersao();
