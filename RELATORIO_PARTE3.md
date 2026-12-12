# UNIVERSIDADE DE SÃO PAULO
## ESCOLA DE ARTES, CIÊNCIAS E HUMANIDADES (EACH - USP)
**Bacharelado em Sistemas de Informação**  
**ACH 2004 — Banco de Dados 1 | Prof. Dr. José de Jesús Pérez-Alcázar**

---

# TRABALHO SEMESTRAL — BANCO DE DADOS DE XADREZ (PARTE 3)

**Integrantes do Grupo:**
- 16983511 — Andrew Luigi Ferreira Lima
- 16834622 — Wender de Castro
- 17014682 — Vinicios Conceição de São José

**SGBD:** PostgreSQL 16  
**Linguagem do Programa de Testes:** Java 17+ (JDBC + Docker)

---

## 1. Arquitetura do Banco de Dados e Carga de Dados

O banco de dados foi implementado em **PostgreSQL 16** com **11 relações** que modelam países, hotéis, salões e meios de retransmissão, participantes (jogadores e árbitros), histórico em campeonatos, acomodações, jogos, escalações e movimentos das partidas. A especialização disjunta de `Participante` utiliza o discriminador `TipoPart` (`'J'` para Jogador e `'A'` para Árbitro), com tabela dedicada `Jogador` para armazenar `Nivel` e triggers auxiliares garantindo a separação entre papéis.

| Tabela | Atributos e Chaves | Papel no Sistema |
| :--- | :--- | :--- |
| **Pais** | `NumPais` (PK), `NomePais` (UQ), `NumClubes` | Países numerados em ordem alfabética e total de clubes. |
| **Hotel** | `NomeHotel` (PK), `EndHotel`, `Telefone` | Hotéis que sediam os jogos e hospedam participantes. |
| **Salao** | `IdSal` (PK), `NomeHotel` (FK), `Capacidade` | Salões vinculados a cada hotel (`Capacidade > 0`). |
| **MedioSal** | `IdSal` (PK, FK), `Medio` (PK) | Meios de retransmissão de cada salão (TV, rádio, vídeo, streaming). |
| **Participante** | `NumAssoc` (PK), `NomeAssoc`, `Endereco`, `TelContato`, `CodPais` (FK), `TipoPart` | Superclasse de jogadores (`'J'`) e árbitros (`'A'`). |
| **Jogador** | `NumAssoc` (PK, FK), `Nivel` | Subclasse com nível técnico de 1 a 10. |
| **CampPart** | `NumAssoc` (PK, FK), `NomeCamp` (PK), `TipoParticip` (PK) | Histórico de campeonatos anteriores (como Jogador ou Árbitro). |
| **Acomoda** | `NomeHotel` (PK, FK), `NumAssoc` (PK, FK), `DataEntrada` (PK), `DataSaida` | Estadias dos participantes, permitindo múltiplos períodos no mesmo hotel. |
| **Jogo** | `CodJogo` (PK), `NumArb` (FK), `IdSal` (FK), `EntrVend`, `DiaJorn`, `MesJorn`, `AnoJorn` | Partidas com data, salão, árbitro e ingressos vendidos. |
| **Joga** | `CodJogo` (PK, FK), `NumJogador` (PK, FK), `Cor` | Associação dos dois jogadores (`Brancas` / `Pretas`) a cada jogo. |
| **Movimento** | `CodJogo` (PK, FK), `IdMov` (PK), `Jogada`, `Comentario` | Entidade fraca com lances e comentários de especialistas. |

O script `sql/02_dados_teste.sql` realiza a carga inicial dentro de uma transação única (`BEGIN ... COMMIT`), inserindo **6 países** (incluindo o Japão sem participantes), **3 hotéis**, **4 salões**, **6 jogadores**, **3 árbitros**, **13 acomodações**, **7 jogos** e **15 movimentos**.

---

## 2. Implementação das 7 Restrições de Integridade (45%)

1. **Restrição 1 — Todo jogo deve ter exatamente dois jogadores:** limite máximo de 2 garantido por `CHECK (Cor IN ('Brancas', 'Pretas'))` + `UNIQUE (CodJogo, Cor)` em `Joga`; exatamente 2 validado no `COMMIT` via `CONSTRAINT TRIGGER ... DEFERRABLE INITIALLY DEFERRED` em `Jogo` e `Joga`.
2. **Restrição 2 — Árbitro não pode arbitrar jogos de jogadores do mesmo país:** 3 triggers imediatos (`BEFORE INSERT OR UPDATE`) em `Joga`, `Jogo` e `Participante` comparando `CodPais` do árbitro e dos jogadores.
3. **Restrição 3 — Todo participante deve participar de pelo menos um jogo:** triggers diferidos (`DEFERRABLE INITIALLY DEFERRED`) em `Participante`, `Joga` e `Jogo` validando no `COMMIT` que jogadores constem em `Joga` e árbitros em `Jogo.NumArb`.
4. **Restrição 4 — Entradas vendidas não podem extrapolar a capacidade do salão:** triggers imediatos em `Jogo` (bloqueando `EntrVend > Capacidade`) e em `Salao` (impedindo reduzir `Capacidade` abaixo do máximo já vendido).
5. **Restrição 5 — Todo jogo deve ter pelo menos um movimento:** triggers diferidos (`DEFERRABLE INITIALLY DEFERRED`) em `Jogo` e `Movimento` validando no `COMMIT` a existência de ao menos um movimento para todo jogo existente.
6. **Restrição 6 — Um jogador não pode jogar contra si mesmo:** garantida estruturalmente pela `PRIMARY KEY (CodJogo, NumJogador)` em `Joga` e reforçada pelo trigger `trg_r6_joga_contra_si_mesmo`.
7. **Restrição 7 — Em uma sala (salão), apenas um jogo por dia:** garantida declarativamente por `CONSTRAINT uq_jogo_salao_dia UNIQUE (IdSal, DiaJorn, MesJorn, AnoJorn)` na tabela `Jogo`.

---

## 3. Consultas SQL e Resultados Esperados (45%)

- **Consulta 1:** Hotel com mais jogos → `Hotel Grand Paulista (4 jogos)`.
- **Consulta 2:** Árbitros de jogos com jogadores do Brasil (parametrizável por `X`) → `Diego Fernández (Argentina)` e `Hannah Fischer (Alemanha)`.
- **Consulta 3:** Jogadores que jogaram somente em hotéis onde estavam acomodados nas datas dos jogos → `Ana Souza (102)`, `Camille Laurent (106)` e `Carlos Silva (101)`.
- **Consulta 4:** Participantes que foram jogadores e árbitros em todos os campeonatos → `Diego Fernández (201)`, `Lukas Weber (104)` e `Roberto Almeida (203)`.
- **Consulta 5:** Programação dos 7 jogos agrupados por hotel, ordenados por data e `IdSal`, exibindo jogadores (Brancas/Pretas + país) e árbitro (+ país).

---

## 4. Aplicação Java + PostgreSQL e Ambiente Docker (10%)

- `docker-compose.yml`: sobe o PostgreSQL 16 já inicializado com `01_schema_e_restricoes.sql` e `02_dados_teste.sql`.
- `DatabaseConfig.java`, `XadrezDAO.java` e `Main.java`: aplicação Java 17+ com PostgreSQL JDBC (`lib/postgresql-42.7.4.jar`) e menu interativo em UTF-8 para executar as 5 consultas parametrizadas e testar as 7 restrições em transações isoladas com `ROLLBACK`.
- `executar_windows.bat` e `pom.xml`: execução imediata no Windows (sem depender de Maven) ou via IntelliJ IDEA / Maven.

### Como Executar o Projeto

1. **Windows (forma recomendada — sem precisar de Maven):** abra o **Docker Desktop** e dê duplo clique em `parte3\executar_windows.bat` (ou execute `cd parte3` e `.\executar_windows.bat`).
2. **Via Maven ou IntelliJ IDEA:** execute `docker compose up -d` na pasta `parte3/` e rode `mvn compile exec:java` (ou execute `br.usp.each.xadrez.Main` no IntelliJ).
3. **PostgreSQL local (sem Docker):** crie o banco `xadrez_db`, execute `sql/01_schema_e_restricoes.sql` e `sql/02_dados_teste.sql`, configure `DB_URL`, `DB_USER` e `DB_PASSWORD` e rode `executar_windows.bat`. Para resetar o banco Docker: `docker compose down -v && docker compose up -d`.
