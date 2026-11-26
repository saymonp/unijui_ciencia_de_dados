-- ==============================================================================
-- TRABALHO 3 - ANÁLISE DE DADOS DO SIASUS (IJUÍ/RS)
-- Script Completo de Criação, Carga e Estruturação do Banco `dbsia`
-- ==============================================================================

-- 1. CRIAÇÃO DO BANCO DE DADOS
CREATE DATABASE IF NOT EXISTS dbsia
  CHARACTER SET latin1
  COLLATE latin1_swedish_ci;

USE dbsia;

SET SESSION sql_mode = '';

-- 2. CRIAÇÃO DAS TABELAS (DDL)
DROP TABLE IF EXISTS pars;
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
    pa_ufdif VARCHAR(10),
    pa_mndif VARCHAR(10),
    INDEX idx_pa_ufmun (pa_ufmun),
    INDEX idx_pa_coduni (pa_coduni),
    INDEX idx_pa_proc_id (pa_proc_id),
    INDEX idx_pa_cbocod (pa_cbocod),
    INDEX idx_pa_cidpri (pa_cidpri),
    INDEX idx_pa_munpcn (pa_munpcn),
    INDEX idx_pa_mvm (pa_mvm)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

DROP TABLE IF EXISTS cadgerrs;
CREATE TABLE cadgerrs (
    cnes VARCHAR(7) PRIMARY KEY,
    fantasia VARCHAR(100),
    nome VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

DROP TABLE IF EXISTS procedimentos;
CREATE TABLE procedimentos (
    ip_cod VARCHAR(10) PRIMARY KEY,
    ip_dscr VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

DROP TABLE IF EXISTS cbo;
CREATE TABLE cbo (
    cbo VARCHAR(6) PRIMARY KEY,
    ds_cbo VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

DROP TABLE IF EXISTS cid;
CREATE TABLE cid (
    cd_cod VARCHAR(4) PRIMARY KEY,
    cd_descr VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

DROP TABLE IF EXISTS tb_municip;
CREATE TABLE tb_municip (
    co_municip VARCHAR(6) PRIMARY KEY,
    ds_nome VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- 3. CARGA EM LOTE DOS ARQUIVOS CSV (61 COLUNAS NO PARS2606a.csv)
LOAD DATA INFILE '/var/lib/mysql-files/PARS2606a.csv'
INTO TABLE pars
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    pa_coduni, pa_gestao, pa_condic, pa_ufmun, pa_regct, pa_incout, pa_incurg,
    pa_tpups, pa_tippre, pa_mn_ind, pa_cnpjcpf, pa_cnpjmnt, pa_cnpj_cc, pa_mvm,
    pa_cmp, pa_proc_id, pa_tpfin, pa_subfin, pa_nivcpl, pa_docorig, pa_autoriz,
    pa_cnsmed, pa_cbocod, pa_motsai, pa_obito, pa_encerr, pa_perman, pa_alta,
    pa_transf, pa_cidpri, pa_cidsec, pa_cidcas, pa_catend, pa_idade,
    @idademin, @idademax, pa_flidade, pa_sexo, pa_racacor, pa_munpcn,
    @v_qtdpro, @v_qtdapr, @v_valpro, @v_valapr,
    pa_ufdif, pa_mndif,
    @dif_val, @nu_vpa_tot, @nu_pa_tot, @pa_indica, @pa_codoco, @pa_flqt,
    @pa_fler, @pa_etnia, @pa_vl_cf, @pa_vl_cl, @pa_vl_inc, @pa_srv_c,
    @pa_ine, @pa_nat_jur, @pa_fntorc, @pa_vl_crd
)
SET
    pa_qtdpro = NULLIF(TRIM(@v_qtdpro), ''),
    pa_qtdapr = NULLIF(TRIM(@v_qtdapr), ''),
    pa_valpro = NULLIF(TRIM(@v_valpro), ''),
    pa_valapr = NULLIF(TRIM(@v_valapr), '');

LOAD DATA INFILE '/var/lib/mysql-files/CADGERRS.csv'
IGNORE INTO TABLE cadgerrs
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@cnes, @fantasia, @nome, @restante)
SET
    cnes = LEFT(TRIM(@cnes), 7),
    fantasia = LEFT(TRIM(@fantasia), 100),
    nome = LEFT(TRIM(@nome), 100);

LOAD DATA INFILE '/var/lib/mysql-files/TB_SIGTAW.csv'
IGNORE INTO TABLE procedimentos
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@ip_cod, @ip_dscr, @restante)
SET
    ip_cod = LEFT(TRIM(@ip_cod), 10),
    ip_dscr = LEFT(TRIM(@ip_dscr), 255);

LOAD DATA INFILE '/var/lib/mysql-files/CBO.csv'
IGNORE INTO TABLE cbo
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@cbo, @ds_cbo, @restante)
SET
    cbo = LEFT(TRIM(@cbo), 6),
    ds_cbo = LEFT(TRIM(@ds_cbo), 255);

LOAD DATA INFILE '/var/lib/mysql-files/S_CID.csv'
IGNORE INTO TABLE cid
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@cd_cod, @cd_descr, @restante)
SET
    cd_cod = LEFT(TRIM(@cd_cod), 4),
    cd_descr = LEFT(TRIM(@cd_descr), 255);

LOAD DATA INFILE '/var/lib/mysql-files/tb_municip.csv'
IGNORE INTO TABLE tb_municip
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@co_municip, @ds_nome, @restante)
SET
    co_municip = LEFT(TRIM(@co_municip), 6),
    ds_nome = LEFT(TRIM(@ds_nome), 100);

-- 4. DIMENSÃO TEMPORAL (DIMTEMPO)
DROP TABLE IF EXISTS dimtempo;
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
DROP VIEW IF EXISTS pa_ijui;

CREATE OR REPLACE VIEW pa_ijui AS
SELECT
    dt.ano AS Ano,
    dt.mes AS Mes,
    dt.anobi AS AnoBimestre,
    dt.anotri AS AnoTrimestre,
    ca.fantasia AS Estabelecimento,
    pro.ip_dscr AS Procedimento,
    cb.ds_cbo AS Ocupacao,
    pa.pa_sexo,
    pa.pa_idade,
    pa.pa_cidpri,
    cid.cd_descr AS Diagnostico,
    mun_est.ds_nome AS MunicipioEstabelecimento,
    mun_pac.ds_nome AS MunicipioPaciente,
    pa.pa_qtdpro,
    pa.pa_qtdapr,
    pa.pa_valpro,
    pa.pa_valapr
FROM pars AS pa
LEFT JOIN cadgerrs AS ca        ON pa.pa_coduni  = ca.cnes
LEFT JOIN procedimentos AS pro  ON pa.pa_proc_id = pro.ip_cod
LEFT JOIN cbo AS cb             ON pa.pa_cbocod  = cb.cbo
LEFT JOIN cid                   ON pa.pa_cidpri  = cid.cd_cod
LEFT JOIN tb_municip AS mun_est ON pa.pa_ufmun   = mun_est.co_municip
LEFT JOIN tb_municip AS mun_pac ON pa.pa_munpcn  = mun_pac.co_municip
LEFT JOIN dimtempo AS dt        ON pa.pa_mvm      = dt.anomes
WHERE pa.pa_ufmun = '431020';

-- 6. VALIDAÇÃO
SELECT COUNT(*) AS Total_Registros_Ijui FROM pa_ijui;
SELECT * FROM pa_ijui LIMIT 5;