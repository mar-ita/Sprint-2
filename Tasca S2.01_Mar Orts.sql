USE transactions;

-- PREGUNTA 2 -- 

-- 2.1. Llistat dels països que estan generant vendes.
SELECT DISTINCT company.country
FROM transaction
JOIN company ON transaction.company_id = company.id
WHERE transaction.declined = 0;

-- 2.2. Des de quants països es generen les vendes.
SELECT COUNT(DISTINCT company.country) AS total_paises
FROM transaction
JOIN company ON transaction.company_id = company.id
WHERE transaction.declined = 0;

-- 2.3. Identifica la companyia amb la mitjana més gran de vendes
SELECT company.company_name, AVG(transaction.amount) AS media_ventas
FROM transaction
JOIN company ON transaction.company_id = company.id
WHERE transaction.declined = 0
GROUP BY company.company_name
ORDER BY media_ventas DESC
LIMIT 1;

-- -------------------- --

-- PREGUNTA 3 --

-- 3.1. Mostra totes les transaccions realitzades per empreses d'Alemanya.
SELECT *
FROM transaction
WHERE company_id IN (
	SELECT id
    FROM company
    WHERE country = 'Germany'
);

-- 3.2. Llista les empreses que han realitzat transaccions per un amount superior a la mitjana de totes les transaccions.

SELECT DISTINCT company_name
FROM company
WHERE id IN (
	SELECT company_id
    FROM transaction
    WHERE amount > (
		SELECT AVG(amount)
        FROM transaction
	)
);

-- 3.3. Eliminaran del sistema les empreses que no tenen transaccions registrades, entrega el llistat d'aquestes empreses.

SELECT *
FROM company
WHERE id NOT IN (
	SELECT DISTINCT company_id
    FROM transaction
);

-- -------------------- --

-- EJERCICIO 4 --

/* La teva tasca és dissenyar i crear una taula anomenada "credit_card" que emmagatzemi detalls crucials sobre les targetes de crèdit. 
La nova taula ha de ser capaç d'identificar de manera única cada targeta i establir una relació adequada amb les altres dues taules ("transaction" i "company"). 
Després de crear la taula serà necessari que ingressis la informació del document denominat "dades_introduir_credit". 
Recorda mostrar el diagrama i realitzar una breu descripció d'aquest. */

-- PASO 1: Creamos la nueva tabla credit_card desde cero
CREATE TABLE IF NOT EXISTS credit_card (
	id VARCHAR(15) PRIMARY KEY,
    iban VARCHAR(50),
    pan VARCHAR(20),
    pin VARCHAR(4),
    cvv VARCHAR(4),
    expiring_date VARCHAR(10)
);

-- PASO 2: Cargamos los datos

-- PASO 3: Conectar la tabla transaction con la nueva tabla a través de la clave foránea (credit_card_id) 
ALTER TABLE transaction
ADD CONSTRAINT fk_transaction_credit_card
FOREIGN KEY (credit_card_id)
REFERENCES credit_card(id);

-- -------------------- --

-- EJERCICIO 5 --

/* El departament de Recursos Humans ha identificat un error en el número de compte associat a la targeta de crèdit amb ID CcU-2938. 
La informació que ha de mostrar-se per a aquest registre és: TR323456312213576817699999. Recorda mostrar que el canvi es va realitzar. */

-- PASO 1: Consultar el estado original del registro y capturar el IBAN erróneo
SELECT id, iban
FROM credit_card
WHERE id = 'CcU-2938';

-- PASO 2: Aplicar el cambio
UPDATE credit_card
SET iban = 'TR323456312213576817699999'
WHERE id = 'CcU-2938';

-- PASO 3: Comprobar el cambio realizado
SELECT id, iban
FROM credit_card
WHERE id = 'CcU-2938';

-- -------------------- --

-- EJERCICIO 6 --

/* En la taula "transaction" ingressa una nova transacció amb la següent informació:

Id : 108B1D1D-5B23-A76C-55EF-C568E49A99DD 
credit_card_id : CcU-9999 
company_id : b-9999 
user_id : 9999 
lat : 829.999 
longitude : -117.999 
amount : 111.11 
declined : 0 */

-- PASO 1: Dar de alta la tarjeta en la tabla credit_card
INSERT INTO credit_card (id, iban, pan, pin, cvv, expiring_date)
VALUES ('CcU-9999', NULL, NULL, NULL, NULL, NULL);

-- PASO 2: Dar de alta la empresa en la tabla company
INSERT INTO company (id, company_name, phone, email, country, website)
VALUES ('b-9999', 'Nueva Empresa S.A.', NULL, NULL, 'Spain', NULL);

-- PASO 3: Ingresar la nueva transacción del enunciado
INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, timestamp, amount, declined)
VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', 9999, 829.999, -117.999, NOW(), 111.11, 0);

-- PASO 4: Comprobación
SELECT *
FROM transaction
WHERE id = '108B1D1D-5B23-A76C-55EF-C568E49A99DD';

-- -------------------- --

-- EJERCICIO 7 --

/* Des de recursos humans et sol·liciten eliminar la columna "pan" de la taula credit_card. 
Recorda mostrar el canvi realitzat. */

-- PASO 1: Consultar el estado original del registro
SELECT *
FROM credit_card
LIMIT 3;

-- PASO 2: Eliminar la columna pan de la tabla credit_card
ALTER TABLE credit_card
DROP COLUMN pan;

-- PASO 3: Comprobar el cambio realizado
SELECT *
FROM credit_card
LIMIT 3;

-- -------------------- --

-- EJERCICIO 8 --

-- PASO 1: Creamos la tabla única de USUARIOS (american + european)
CREATE TABLE IF NOT EXISTS dim_users(
	id INT PRIMARY KEY,
    name VARCHAR(100),
    surname VARCHAR(100),
    phone VARCHAR(50),
    email VARCHAR(150),
    birth_date VARCHAR(50),
    country VARCHAR(100),
    city VARCHAR(100),
    postal_code VARCHAR(50),
    address VARCHAR(255),
    signup_date VARCHAR(50),
    user_segment VARCHAR(100),
    income_band VARCHAR(50)
);

-- PASO 2: Creamos la tabla de EMPRESAS
CREATE TABLE IF NOT EXISTS dim_companies(
	company_id VARCHAR(50) PRIMARY KEY,
    company_name VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(150),
    country VARCHAR(100),
    website VARCHAR(255),
    merchant_category VARCHAR(100),
    merchant_price_position VARCHAR(50)
);

-- PASO 3: Creamos la tabla de TARJETAS
CREATE TABLE IF NOT EXISTS dim_credit_cards(
	id VARCHAR(50) PRIMARY KEY,
    user_id INT,
    iban VARCHAR(100),
    pan VARCHAR(100),
    pin VARCHAR(10),
    cvv VARCHAR(10),
    track1 VARCHAR(100),
    track2 VARCHAR(100),
    expiring_date VARCHAR(20),
    card_type VARCHAR(50),
    card_renewal_flag TINYINT
);

-- PASO 4: Creamos la tabla central de TRANSACCIONES (que se conecta con las otras tres)
CREATE TABLE IF NOT EXISTS fact_transactions(
	id VARCHAR(255) PRIMARY KEY,
    card_id VARCHAR(50),
    business_id VARCHAR(50),
    timestamp DATETIME,
    amount DECIMAL(10,2),
    declined TINYINT,
    product_ids VARCHAR(255),
    user_id INT,
    lat DECIMAL(10,6),
    longitude DECIMAL(10,6),
    discount_amount DECIMAL(10,2),
    tax_amount DECIMAL(10,2),
    shipping_amount DECIMAL(10,2),
    channel VARCHAR(50),
    campaign_id VARCHAR(100),
    device_type VARCHAR(50),
    is_international TINYINT,
    decline_reason VARCHAR(255),
    distance_km DECIMAL(10,2)
);

-- PASO 5: Creamos puente hacia la tabla de usuarios
ALTER TABLE fact_transactions
ADD CONSTRAINT fk_transaction_to_users
FOREIGN KEY (user_id) 
REFERENCES dim_users(id);

-- PARA PODER CREAR EL PUENTE Y QUE NO DE ERROR PORQUE HAY USUARIOS QUE EXISTEN EN fact_transactions PERO NO EN dim_users:
-- 1 - APAGAMOS LA VERIFICACIÓN DE DATOS EXISTENTES:
SET FOREIGN_KEY_CHECKS = 0;
-- 2 - HACEMOS EL PASO 5
-- 3 - VOLVEMOS A ENCENDER LA SEGURIDAD
 SET FOREIGN_KEY_CHECKS = 1;

-- PASO 6: Creamos puente hacia la tabla de empresas
ALTER TABLE fact_transactions
ADD CONSTRAINT fk_transaction_to_companies
FOREIGN KEY (business_id) 
REFERENCES dim_companies(company_id);

-- PASO 7: Creamos puente hacia la tabla de tarjetas
ALTER TABLE fact_transactions
ADD CONSTRAINT fk_transaction_to_creditcards
FOREIGN KEY (card_id) 
REFERENCES dim_credit_cards(id);

-- -------------------- --

-- EJERCICIO 9 --

/* Realitza una subconsulta que mostri tots els usuaris amb més de 80 transaccions 
utilitzant almenys 2 taules. */

SELECT *
FROM dim_users
WHERE id IN (
	SELECT user_id
	FROM fact_transactions
	GROUP BY user_id
	HAVING COUNT(*) > 80
);	

-- ------------------- --

-- EJERCICIO 10 --

/* Mostra la mitjana d'amount per IBAN de les targetes de crèdit 
a la companyia Donec Ltd, utilitza almenys 2 taules. */

SELECT  dim_credit_cards.iban,
		ROUND(AVG(fact_transactions.amount),2) AS mitjana_import
FROM fact_transactions
JOIN dim_credit_cards
	ON fact_transactions.card_id = dim_credit_cards.id
WHERE fact_transactions.business_id = (
	SELECT company_id
    FROM dim_companies
    WHERE company_name = 'Donec Ltd'
)
GROUP BY dim_credit_cards.iban;


-- -------------------- --
-- N I V E L 2 --
-- -------------------- --

-- EJERCICIO 1

/* Identifica els cinc dies que es va generar la quantitat més gran d'ingressos 
a l'empresa per vendes. Mostra la data de cada transacció juntament 
amb el total de les vendes. */

SELECT DATE(timestamp) AS data_transaccio,
	   ROUND(SUM(amount), 2) AS total_vendes
FROM fact_transactions
WHERE declined = 0
GROUP BY data_transaccio
ORDER BY total_vendes DESC
LIMIT 5;

-- -------------------- --







TRUNCATE TABLE fact_transactions;


SELECT MIN(id), MAX(id), COUNT(*)
FROM dim_users;

SELECT COUNT(*)
FROM fact_transactions;

DROP TABLE IF EXISTS fact_transactions;