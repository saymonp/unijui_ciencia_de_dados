-- ==============================================================================
-- TRABALHO 3 - ANÁLISE DE DADOS DO SIASUS (IJUÍ/RS)
-- Script Completo de Criação, Carga e Estruturação do Banco `dbsia` (Docker)
-- ==============================================================================

-- 1. CRIAÇÃO DO BANCO DE DADOS (REINÍCIO LIMPO)
DROP DATABASE IF EXISTS dbsia;
CREATE DATABASE dbsia
  CHARACTER SET latin1
  COLLATE latin1_swedish_ci;

USE dbsia;

-- 2. CRIAÇÃO DAS TABELAS (DDL)
CREATE TABLE pars (
    pa_coduni CHAR(7),
    pa_gestao CHAR(6),
    pa_condic CHAR(2),
    pa_ufmun CHAR(6),
    pa_regct CHAR(4),
    pa_incout CHAR(4),
    pa_incurg CHAR(4),
    pa_tpups CHAR(2),
    pa_tippre CHAR(2),
    pa_mn_ind CHAR(1),
    pa_cnpjcpf VARCHAR(14),
    pa_cnpjmnt VARCHAR(14),
    pa_cnpj_cc VARCHAR(14),
    pa_mvm CHAR(6),
    pa_cmp CHAR(6),
    pa_proc_id CHAR(10),
    pa_tpfin CHAR(2),
    pa_subfin CHAR(4),
    pa_nivcpl CHAR(1),
    pa_docorig CHAR(1),
    pa_autoriz VARCHAR(13),
    pa_cnsmed VARCHAR(15),
    pa_cbocod CHAR(6),
    pa_motsai CHAR(2),
    pa_obito CHAR(1),
    pa_encerr CHAR(1),
    pa_perman CHAR(1),
    pa_alta CHAR(1),
    pa_transf CHAR(1),
    pa_cidpri CHAR(4),
    pa_cidsec CHAR(4),
    pa_cidcas CHAR(4),
    pa_catend CHAR(2),
    pa_idade CHAR(3),
    pa_flidade CHAR(1),
    pa_sexo CHAR(1),
    pa_racacor CHAR(2),
    pa_munpcn CHAR(6),
    pa_qtdpro DECIMAL(11,0),
    pa_qtdapr DECIMAL(11,0),
    pa_valpro DECIMAL(20,2),
    pa_valapr DECIMAL(20,2),
    pa_ufdif CHAR(1),
    pa_mndif CHAR(1),
    INDEX idx_pa_ufmun (pa_ufmun),
    INDEX idx_pa_coduni (pa_coduni),
    INDEX idx_pa_proc_id (pa_proc_id),
    INDEX idx_pa_cbocod (pa_cbocod),
    INDEX idx_pa_cidpri (pa_cidpri),
    INDEX idx_pa_munpcn (pa_munpcn),
    INDEX idx_pa_mvm (pa_mvm)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE cadgerrs (
    cnes VARCHAR(7) PRIMARY KEY,
    fantasia VARCHAR(100),
    nome VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE procedimentos (
    ip_cod VARCHAR(10) PRIMARY KEY,
    ip_dscr VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE cbo (
    cbo VARCHAR(6) PRIMARY KEY,
    ds_cbo VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE cid (
    cd_cod VARCHAR(4) PRIMARY KEY,
    cd_descr VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE tb_municip (
    co_municip VARCHAR(6) PRIMARY KEY,
    ds_nome VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- 3. CARGA EM LOTE DOS ARQUIVOS CSV (DML)

-- 3.1 PARS (62 colunas, separador ',')
LOAD DATA INFILE '/var/lib/mysql-files/PARS2606a.csv'
INTO TABLE pars
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    pa_coduni, pa_gestao, pa_condic, pa_ufmun, pa_regct, pa_incout, pa_incurg,
    pa_tpups, pa_tippre, pa_mn_ind, pa_cnpjcpf, pa_cnpjmnt, pa_cnpj_cc, pa_mvm,
    pa_cmp, pa_proc_id, pa_tpfin, pa_subfin, pa_nivcpl, pa_docorig, pa_autoriz,
    pa_cnsmed, pa_cbocod, pa_motsai, pa_obito, pa_encerr, pa_perman, pa_alta,
    pa_transf, pa_cidpri, pa_cidsec, pa_cidcas, pa_catend, pa_idade,
    @ignorar, @ignorar,
    pa_flidade, pa_sexo, pa_racacor, pa_munpcn,
    @v_qtdpro, @v_qtdapr, @v_valpro, @v_valapr,
    pa_ufdif, pa_mndif,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar
)
SET
    pa_qtdpro = NULLIF(TRIM(@v_qtdpro), ''),
    pa_qtdapr = NULLIF(TRIM(@v_qtdapr), ''),
    pa_valpro = NULLIF(TRIM(@v_valpro), ''),
    pa_valapr = NULLIF(TRIM(@v_valapr), '');

-- 3.2 CADGERRS (22 colunas, separador ',')
LOAD DATA INFILE '/var/lib/mysql-files/CADGERRS.csv'
IGNORE INTO TABLE cadgerrs
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @cnes, @ignorar, @fantasia, @nome,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar, @ignorar
)
SET
    cnes     = LPAD(TRIM(REPLACE(@cnes, '\r', '')), 7, '0'),
    fantasia = LEFT(TRIM(REPLACE(@fantasia, '\r', '')), 100),
    nome     = LEFT(TRIM(REPLACE(@nome, '\r', '')), 100);

-- 3.3 TB_SIGTAW (2 colunas, separador ',')
LOAD DATA INFILE '/var/lib/mysql-files/TB_SIGTAW.csv'
IGNORE INTO TABLE procedimentos
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(@ip_cod, @ip_dscr)
SET
    ip_cod  = LPAD(TRIM(@ip_cod), 10, '0'),
    ip_dscr = LEFT(TRIM(@ip_dscr), 255);

-- 3.4 CBO (2 colunas, separador ',')
LOAD DATA INFILE '/var/lib/mysql-files/CBO.csv'
IGNORE INTO TABLE cbo
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(@cbo, @ds_cbo)
SET
    cbo    = LPAD(TRIM(@cbo), 6, '0'),
    ds_cbo = LEFT(TRIM(@ds_cbo), 255);

-- 3.5 S_CID (9 colunas, separador ',')
LOAD DATA INFILE '/var/lib/mysql-files/S_CID.csv'
IGNORE INTO TABLE cid
CHARACTER SET latin1
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @cd_cod, @ignorar, @ignorar, @ignorar, @cd_descr,
    @ignorar, @ignorar, @ignorar, @ignorar
)
SET
    cd_cod   = LEFT(TRIM(REPLACE(@cd_cod, '\r', '')), 4),
    cd_descr = LEFT(TRIM(REPLACE(@cd_descr, '\r', '')), 255);

-- 3.6 tb_municip (24 colunas, separador ';')
LOAD DATA INFILE '/var/lib/mysql-files/tb_municip.csv'
IGNORE INTO TABLE tb_municip
CHARACTER SET latin1
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    @co_municip, @ignorar, @ignorar, @ignorar, @ds_nome,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar, @ignorar,
    @ignorar, @ignorar, @ignorar, @ignorar
)
SET
    co_municip = LPAD(TRIM(REPLACE(@co_municip, '\r', '')), 6, '0'),
    ds_nome    = LEFT(TRIM(REPLACE(@ds_nome, '\r', '')), 100);

-- 4. DIMENSÃO TEMPORAL (DIMTEMPO - 2008 a 2030)
CREATE TABLE dimtempo (
    anomes CHAR(6) PRIMARY KEY,
    ano INT NOT NULL,
    mes INT NOT NULL,
    anobi VARCHAR(10) NOT NULL,
    anotri VARCHAR(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

INSERT INTO dimtempo (anomes, ano, mes, anobi, anotri)
WITH RECURSIVE meses AS (
    SELECT DATE('2008-01-01') AS dt
    UNION ALL
    SELECT DATE_ADD(dt, INTERVAL 1 MONTH)
    FROM meses
    WHERE dt < '2030-12-01'
)
SELECT
    DATE_FORMAT(dt, '%Y%m') AS anomes,
    YEAR(dt) AS ano,
    MONTH(dt) AS mes,
    CONCAT(YEAR(dt), '-B', CEIL(MONTH(dt) / 2)) AS anobi,
    CONCAT(YEAR(dt), '-T', QUARTER(dt)) AS anotri
FROM meses;

-- 5. VIEW pa_ijui (Ijuí - IBGE 431020)
CREATE OR REPLACE VIEW pa_ijui AS
SELECT
    dt.ano AS Ano,
    dt.mes AS Mes,
    dt.anobi AS AnoBimestre,
    dt.anotri AS AnoTrimestre,
    COALESCE(NULLIF(TRIM(ca.fantasia), ''), NULLIF(TRIM(ca.nome), ''), pa.pa_coduni) AS Estabelecimento,
    COALESCE(NULLIF(TRIM(pro.ip_dscr), ''), pa.pa_proc_id) AS Procedimento,
    COALESCE(NULLIF(TRIM(cb.ds_cbo), ''), pa.pa_cbocod) AS Ocupacao,
    pa.pa_sexo,
    pa.pa_idade,
    pa.pa_cidpri,
    COALESCE(NULLIF(TRIM(cid.cd_descr), ''), pa.pa_cidpri) AS Diagnostico,
    COALESCE(NULLIF(TRIM(mun_est.ds_nome), ''), pa.pa_ufmun) AS MunicipioEstabelecimento,
    COALESCE(NULLIF(TRIM(mun_pac.ds_nome), ''), pa.pa_munpcn) AS MunicipioPaciente,
    pa.pa_qtdpro,
    pa.pa_qtdapr,
    pa.pa_valpro,
    pa.pa_valapr
FROM pars AS pa
LEFT JOIN cadgerrs AS ca        ON LPAD(TRIM(pa.pa_coduni), 7, '0')  = ca.cnes
LEFT JOIN procedimentos AS pro  ON LPAD(TRIM(pa.pa_proc_id), 10, '0') = pro.ip_cod
LEFT JOIN cbo AS cb             ON LPAD(TRIM(pa.pa_cbocod), 6, '0')  = cb.cbo
LEFT JOIN cid                   ON TRIM(pa.pa_cidpri)                = cid.cd_cod
LEFT JOIN tb_municip AS mun_est ON LPAD(TRIM(pa.pa_ufmun), 6, '0')   = mun_est.co_municip
LEFT JOIN tb_municip AS mun_pac ON LPAD(TRIM(pa.pa_munpcn), 6, '0')  = mun_pac.co_municip
LEFT JOIN dimtempo AS dt        ON TRIM(pa.pa_mvm)                   = dt.anomes
WHERE TRIM(pa.pa_ufmun) = '431020';

-- 6. VALIDAÇÃO FINAL
SELECT 'pars' AS tabela, COUNT(*) AS registros FROM pars
UNION ALL SELECT 'cadgerrs', COUNT(*) FROM cadgerrs
UNION ALL SELECT 'procedimentos', COUNT(*) FROM procedimentos
UNION ALL SELECT 'cbo', COUNT(*) FROM cbo
UNION ALL SELECT 'cid', COUNT(*) FROM cid
UNION ALL SELECT 'tb_municip', COUNT(*) FROM tb_municip
UNION ALL SELECT 'pa_ijui (VIEW)', COUNT(*) FROM pa_ijui;

SELECT * FROM pa_ijui WHERE Diagnostico IS NOT NULL LIMIT 5;