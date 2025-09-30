-- ========================================
-- SCRIPT DDL: Holding Carpenter SPA
-- PRY2204 - Semana 7 - Modelamiento de BD
-- ========================================

-- ========================================
-- BORRADO DE OBJETOS EXISTENTES 
-- ========================================

-- Borrar secuencias
DROP SEQUENCE seq_compania;
DROP SEQUENCE seq_comuna;

-- Borrar tablas (débiles a fuertes)
DROP TABLE dominio CASCADE CONSTRAINTS;
DROP TABLE titulacion CASCADE CONSTRAINTS;
DROP TABLE personal CASCADE CONSTRAINTS;
DROP TABLE compania CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE titulo CASCADE CONSTRAINTS;
DROP TABLE genero CASCADE CONSTRAINTS;
DROP TABLE estado_civil CASCADE CONSTRAINTS;
DROP TABLE idioma CASCADE CONSTRAINTS;
DROP TABLE region CASCADE CONSTRAINTS;

-- ===============================================
-- CASO 1: CREACIÓN DE TABLAS INDEPENDIENTES
-- ===============================================

-- Tabla REGION (IDENTITY: inicia 7, incrementa 2)
CREATE TABLE region (
    id_region NUMBER(2) GENERATED ALWAYS AS IDENTITY (START WITH 7 INCREMENT BY 2),
    nombre_region VARCHAR2(25) NOT NULL
);

-- Tabla IDIOMA (IDENTITY: inicia 25, incrementa 3)
CREATE TABLE idioma (
    id_idioma NUMBER(3) GENERATED ALWAYS AS IDENTITY (START WITH 25 INCREMENT BY 3),
    nombre_idioma VARCHAR2(30) NOT NULL
);

-- Tabla ESTADO_CIVIL
CREATE TABLE estado_civil (
    id_estado_civil VARCHAR2(2) NOT NULL,
    descripcion_est_civil VARCHAR2(25) NOT NULL
);

-- Tabla GENERO
CREATE TABLE genero (
    id_genero VARCHAR2(3) NOT NULL,
    descripcion_genero VARCHAR2(25) NOT NULL
);

-- Tabla TITULO
CREATE TABLE titulo (
    id_titulo VARCHAR2(3) NOT NULL,
    descripcion_titulo VARCHAR2(60) NOT NULL
);

-- ===============================================
-- TABLAS CON DEPENDENCIAS
-- ===============================================

-- Tabla COMUNA (depende de REGION)
CREATE TABLE comuna (
    id_comuna NUMBER(5) NOT NULL,
    comuna_nombre VARCHAR2(25) NOT NULL,
    cod_region NUMBER(2) NOT NULL
);

-- Tabla COMPANIA (depende de COMUNA)
CREATE TABLE compania (
    id_empresa NUMBER(2) NOT NULL,
    nombre_empresa VARCHAR2(25) NOT NULL,
    calle VARCHAR2(50) NOT NULL,
    numeracion NUMBER(5) NOT NULL,
    renta_promedio NUMBER(10) NOT NULL,
    pct_aumento NUMBER(4,3) NOT NULL,
    cod_comuna NUMBER(5) NOT NULL,
    cod_region NUMBER(2) NOT NULL
);

-- Tabla PERSONAL (depende de múltiples tablas)
CREATE TABLE personal (
    rut_persona NUMBER(8) NOT NULL,
    dv_persona CHAR(1) NOT NULL,
    primer_nombre VARCHAR2(25) NOT NULL,
    segundo_nombre VARCHAR2(25),
    primer_apellido VARCHAR2(25) NOT NULL,
    segundo_apellido VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    email VARCHAR2(100),
    calle VARCHAR2(50) NOT NULL,
    numeracion NUMBER(5) NOT NULL,
    sueldo NUMBER(5) NOT NULL,
    cod_comuna NUMBER(5) NOT NULL,
    cod_region NUMBER(2) NOT NULL,
    cod_genero VARCHAR2(3) NOT NULL,
    cod_estado_civil VARCHAR2(2) NOT NULL,
    cod_empresa NUMBER(2) NOT NULL,
    encargado_rut NUMBER(8)
);

-- Tabla TITULACION (depende de TITULO y PERSONAL)
CREATE TABLE titulacion (
    cod_titulo VARCHAR2(3) NOT NULL,
    persona_rut NUMBER(8) NOT NULL,
    fecha_titulacion DATE NOT NULL
);

-- Tabla DOMINIO (depende de IDIOMA y PERSONAL)
CREATE TABLE dominio (
    id_idioma NUMBER(3) NOT NULL,
    persona_rut NUMBER(8) NOT NULL,
    nivel VARCHAR2(25) NOT NULL
);

-- ===============================================
-- AGREGAR CLAVES PRIMARIAS
-- ===============================================

ALTER TABLE region ADD CONSTRAINT region_pk PRIMARY KEY (id_region);
ALTER TABLE idioma ADD CONSTRAINT idioma_pk PRIMARY KEY (id_idioma);
ALTER TABLE estado_civil ADD CONSTRAINT estado_civil_pk PRIMARY KEY (id_estado_civil);
ALTER TABLE genero ADD CONSTRAINT genero_pk PRIMARY KEY (id_genero);
ALTER TABLE titulo ADD CONSTRAINT titulo_pk PRIMARY KEY (id_titulo);
ALTER TABLE comuna ADD CONSTRAINT comuna_pk PRIMARY KEY (id_comuna, cod_region);
ALTER TABLE compania ADD CONSTRAINT compania_pk PRIMARY KEY (id_empresa);
ALTER TABLE personal ADD CONSTRAINT personal_pk PRIMARY KEY (rut_persona);
ALTER TABLE titulacion ADD CONSTRAINT titulacion_pk PRIMARY KEY (cod_titulo, persona_rut);
ALTER TABLE dominio ADD CONSTRAINT dominio_pk PRIMARY KEY (id_idioma, persona_rut);


-- ===============================================
-- AGREGAR CLAVES FORÁNEAS
-- ===============================================

ALTER TABLE comuna ADD CONSTRAINT comuna_region_fk 
    FOREIGN KEY (cod_region) REFERENCES region(id_region);

ALTER TABLE compania ADD CONSTRAINT compania_comuna_fk 
    FOREIGN KEY (cod_comuna, cod_region) REFERENCES comuna(id_comuna, cod_region);

ALTER TABLE personal ADD CONSTRAINT personal_compania_fk 
    FOREIGN KEY (cod_empresa) REFERENCES compania(id_empresa);

ALTER TABLE personal ADD CONSTRAINT personal_comuna_fk 
    FOREIGN KEY (cod_comuna, cod_region) REFERENCES comuna(id_comuna, cod_region);

ALTER TABLE personal ADD CONSTRAINT personal_genero_fk 
    FOREIGN KEY (cod_genero) REFERENCES genero(id_genero);

ALTER TABLE personal ADD CONSTRAINT personal_estado_civil_fk 
    FOREIGN KEY (cod_estado_civil) REFERENCES estado_civil(id_estado_civil);

ALTER TABLE personal ADD CONSTRAINT personal_personal_fk 
    FOREIGN KEY (encargado_rut) REFERENCES personal(rut_persona);

ALTER TABLE titulacion ADD CONSTRAINT titulacion_titulo_fk 
    FOREIGN KEY (cod_titulo) REFERENCES titulo(id_titulo);

ALTER TABLE titulacion ADD CONSTRAINT titulacion_personal_fk 
    FOREIGN KEY (persona_rut) REFERENCES personal(rut_persona);

ALTER TABLE dominio ADD CONSTRAINT dominio_idioma_fk 
    FOREIGN KEY (id_idioma) REFERENCES idioma(id_idioma);

ALTER TABLE dominio ADD CONSTRAINT dominio_personal_fk 
    FOREIGN KEY (persona_rut) REFERENCES personal(rut_persona);

-- ===============================================
-- RESTRICCIONES ADICIONALES
-- ===============================================

-- Restricción UNIQUE para nombre de empresa
ALTER TABLE compania ADD CONSTRAINT compania_nombre_un UNIQUE (nombre_empresa);

-- ===============================================
-- CASO 2: MODIFICACIONES CON ALTER TABLE
-- ===============================================

-- Email único aunque sea opcional
ALTER TABLE personal ADD CONSTRAINT personal_email_un UNIQUE (email);

-- Dígito verificador debe estar en el listado: 0,1,2,3,4,5,6,7,8,9,'K'
ALTER TABLE personal ADD CONSTRAINT personal_dv_ck 
    CHECK (dv_persona IN ('0','1','2','3','4','5','6','7','8','9','K'));

-- Sueldo mínimo de 450.000 pesos
ALTER TABLE personal ADD CONSTRAINT personal_sueldo_ck 
    CHECK (sueldo >= 450000);
    
    
    -- ===============================================
-- CASO 3: CREACIÓN DE SECUENCIAS Y POBLAMIENTO
-- ===============================================

-- Crear secuencia para COMUNA (inicia 1101, incrementa 6)
CREATE SEQUENCE seq_comuna
    START WITH 1101
    INCREMENT BY 6
    NOCYCLE;

-- Crear secuencia para COMPANIA (inicia 10, incrementa 5)
CREATE SEQUENCE seq_compania
    START WITH 10
    INCREMENT BY 5
    NOCYCLE;

-- ===============================================
-- POBLAMIENTO DE TABLAS (orden: fuerte a débil)
-- ===============================================

-- Poblar tabla REGION (usa IDENTITY automático)
INSERT INTO region (nombre_region) VALUES ('Tarapacá');
INSERT INTO region (nombre_region) VALUES ('Antofagasta');
INSERT INTO region (nombre_region) VALUES ('Atacama');
INSERT INTO region (nombre_region) VALUES ('Coquimbo');
INSERT INTO region (nombre_region) VALUES ('Valparaíso');
INSERT INTO region (nombre_region) VALUES ('Metropolitana');
INSERT INTO region (nombre_region) VALUES ('O''Higgins');

-- Poblar tabla IDIOMA (usa IDENTITY automático)
INSERT INTO idioma (nombre_idioma) VALUES ('Inglés');
INSERT INTO idioma (nombre_idioma) VALUES ('Francés');
INSERT INTO idioma (nombre_idioma) VALUES ('Alemán');
INSERT INTO idioma (nombre_idioma) VALUES ('Italiano');
INSERT INTO idioma (nombre_idioma) VALUES ('Portugués');

-- Poblar tabla COMUNA (usa secuencia seq_comuna)
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Arica', 7);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Putre', 7);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Calama', 9);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Antofagasta', 9);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Copiapó', 11);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Vallenar', 11);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'La Serena', 13);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Coquimbo', 13);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Valparaíso', 15);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Viña del Mar', 15);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Santiago', 17);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Las Condes', 17);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'Rancagua', 19);
INSERT INTO comuna VALUES (seq_comuna.NEXTVAL, 'San Fernando', 19);

-- Poblar tabla COMPANIA (usa secuencia seq_compania)
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Tech Solutions', 'Av. Providencia', 1234, 850000, 0.12, 1101, 7);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Global Retail', 'Av. Las Condes', 5678, 750000, 0.10, 1143, 17);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Mining Corp', 'Av. Pedro de Valdivia', 9012, 950000, 0.15, 1113, 9);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Finance Plus', 'Av. Apoquindo', 3456, 800000, 0.08, 1143, 17);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Logistics Pro', 'Av. Libertador', 7890, 650000, 0.14, 1131, 15);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Energy Group', 'Av. Costanera', 2468, 900000, 0.11, 1125, 13);
INSERT INTO compania VALUES (seq_compania.NEXTVAL, 'Health Care', 'Av. Matta', 1357, 700000, 0.09, 1149, 17);

-- Confirmar transacciones
COMMIT;


-- ===============================================
-- CASO 4: CONSULTAS SELECT - INFORMES SOLICITADOS
-- ===============================================

-- INFORME 1: Simulación de Renta Promedio
-- Información de todas las empresas con simulación de aumento
SELECT 
    nombre_empresa AS "Nombre Empresa",
    calle || ' ' || numeracion AS "Dirección Completa",
    renta_promedio AS "Renta Promedio",
    ROUND(renta_promedio * (1 + pct_aumento), 0) AS "Renta Promedio Simulada"
FROM compania
ORDER BY renta_promedio DESC, nombre_empresa ASC;

-- INFORME 2: Nueva simulación con 15% adicional
-- Añade 15% adicional a los porcentajes actuales
SELECT 
    id_empresa AS "ID Empresa",
    nombre_empresa AS "Nombre Empresa", 
    renta_promedio AS "Renta Promedio Actual",
    ROUND((pct_aumento + 0.15) * 100, 1) AS "Porcentaje Aumentado 15%",
    ROUND(renta_promedio * (1 + pct_aumento + 0.15), 0) AS "Renta Promedio Incrementada"
FROM compania
ORDER BY renta_promedio ASC, nombre_empresa DESC;

-- ===============================================
-- CONSULTAS ADICIONALES DE VERIFICACIÓN
-- ===============================================

-- Verificar datos insertados
SELECT 'REGION' AS tabla, COUNT(*) AS registros FROM region
UNION ALL
SELECT 'IDIOMA', COUNT(*) FROM idioma  
UNION ALL
SELECT 'COMUNA', COUNT(*) FROM comuna
UNION ALL
SELECT 'COMPANIA', COUNT(*) FROM compania;

-- Verificar secuencias
SELECT seq_comuna.CURRVAL AS "Último valor COMUNA" FROM dual;
SELECT seq_compania.CURRVAL AS "Último valor COMPANIA" FROM dual;
COMMIT;

-- ===============================================
-- VERIFICACIÓN FINAL DE POBLAMIENTO
-- ===============================================

-- Verificar todas las tablas pobladas
SELECT 'REGION' AS tabla, COUNT(*) AS registros FROM region
UNION ALL
SELECT 'IDIOMA', COUNT(*) FROM idioma  
UNION ALL
SELECT 'COMUNA', COUNT(*) FROM comuna
UNION ALL
SELECT 'COMPANIA', COUNT(*) FROM compania
UNION ALL
SELECT 'ESTADO_CIVIL', COUNT(*) FROM estado_civil
UNION ALL
SELECT 'GENERO', COUNT(*) FROM genero
UNION ALL
SELECT 'TITULO', COUNT(*) FROM titulo
ORDER BY tabla;

-- ============
-- ¡¡ Fin !!
-- ============

    
    