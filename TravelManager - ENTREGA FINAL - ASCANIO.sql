CREATE DATABASE IF NOT EXISTS travelmanager;
USE travelmanager;
CREATE TABLE IF NOT EXISTS pasajeros ( 
id_pasajero  INT PRIMARY KEY AUTO_INCREMENT, 
nombre VARCHAR (50) NOT NULL,
apellido VARCHAR (80) NOT NULL,
dni INT UNIQUE NOT NULL,
edad INT UNSIGNED DEFAULT NULL);

INSERT INTO pasajeros (nombre, apellido, dni, edad) VALUES
('Juan', 'Pérez', 12345678, 30),
('María', 'Gómez', 87654321, 25),
('Carlos', 'Ramírez', 23456789, 40),
('Laura', 'Fernández', 34567890, 22),
('Miguel', 'Sosa', 45678901, 35),
('Sofía', 'Vargas', 56789012, 28),
('Andrés', 'López', 67890123, 33),
('Lucía', 'Martínez', 78901234, 27),
('Diego', 'Rodríguez', 89012345, 31),
('Valeria', 'Castro', 90123456, 26);

SELECT * FROM pasajeros;

CREATE TABLE IF NOT EXISTS coberturas ( 
id_cobertura  INT PRIMARY KEY AUTO_INCREMENT, 
nombre_cobertura VARCHAR (80) NOT NULL
);

INSERT INTO coberturas (nombre_cobertura) VALUES
('Bronce'),
('Plata'),
('Oro'),
('Platino'),
('Diamante');

SELECT * FROM coberturas;

CREATE TABLE IF NOT EXISTS destinos ( 
id_destino INT PRIMARY KEY AUTO_INCREMENT, 
pais VARCHAR (50) NOT NULL,
ciudad VARCHAR (80) NOT NULL
);

INSERT INTO destinos (pais, ciudad) VALUES
('España', 'Barcelona'),
('Francia', 'París'),
('Italia', 'Roma'),
('Estados Unidos', 'Nueva York'),
('Reino Unido', 'Londres'),
('Japón', 'Tokio'),
('Australia', 'Sídney'),
('Brasil', 'Río de Janeiro');

SELECT * FROM destinos;

CREATE VIEW view_paises_con_cobertura AS SELECT DISTINCT pais FROM travelmanager.destinos;

CREATE TABLE IF NOT EXISTS contrataciones (

id_pasajero INT,
id_cobertura INT,
id_destino INT,
PRIMARY KEY (id_pasajero, id_cobertura, id_destino),
FOREIGN KEY (id_pasajero) REFERENCES pasajeros (id_pasajero),
FOREIGN KEY (id_cobertura) REFERENCES coberturas (id_cobertura),
FOREIGN KEY (id_destino) REFERENCES destinos (id_destino));



INSERT INTO contrataciones (id_pasajero, id_cobertura, id_destino) VALUES
(1, 3, 5),
(2, 2, 7),
(3, 4, 3),
(4, 3, 8),
(5, 5, 2),
(6, 1, 3),
(7, 2, 6);

SELECT * FROM contrataciones;

CREATE VIEW view_clientes AS SELECT nombre, apellido FROM travelmanager.pasajeros;

CREATE VIEW view_pasajeros_mayores_30 AS SELECT id_pasajero, nombre, apellido, edad 
FROM travelmanager.pasajeros
WHERE edad > 30;

SELECT * FROM view_clientes;

SELECT  p.nombre, p.apellido,p.dni, co.nombre_cobertura, d.pais
FROM pasajeros p
INNER JOIN contrataciones c ON p.id_pasajero = c.id_pasajero
INNER JOIN coberturas co ON c.id_cobertura = co.id_cobertura
INNER JOIN destinos d ON c.id_destino = d.id_destino;


CREATE VIEW view_pasajeros_contrataciones AS
 SELECT 
p.id_pasajero,
CONCAT (p.nombre, " ", p.apellido) AS nombre_entero,
p.dni,
co.nombre_cobertura
FROM pasajeros p
INNER JOIN contrataciones c ON p.id_pasajero = c.id_pasajero
INNER JOIN coberturas co ON c.id_cobertura = co.id_cobertura
INNER JOIN destinos d ON c.id_destino = d.id_destino;


SELECT * FROM view_pasajeros_contrataciones;

DELIMITER //
CREATE FUNCTION buscar_pasajero_por_dni(dni_int INT)
RETURNS VARCHAR(150)
DETERMINISTIC
BEGIN
    DECLARE nombre_completo VARCHAR(150);
    SELECT CONCAT(nombre, ' ', apellido)
    INTO nombre_completo
    FROM pasajeros
    WHERE dni = dni_int;
    RETURN nombre_completo;
END //
DELIMITER ;

SELECT Buscar_pasajero_por_dni(12345678) AS nombre_pasajero;

DELIMITER //

CREATE FUNCTION contrataciones_por_cobertura(n_cobertura VARCHAR(80))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total_contrataciones INT;

    SELECT COUNT(*)
    INTO total_contrataciones
    FROM contrataciones c
    INNER JOIN coberturas co ON c.id_cobertura = co.id_cobertura
    WHERE co.nombre_cobertura = n_cobertura;

    RETURN total_contrataciones;
END //
DELIMITER ;
SELECT contrataciones_por_cobertura('bronce') AS cantidad_contrataciones;

DELIMITER //
CREATE PROCEDURE insertar_pasajero (
    IN p_nombre VARCHAR(50),
    IN p_apellido VARCHAR(80),
    IN p_dni INT,
    IN p_edad INT
)
BEGIN
    IF p_nombre = '' OR p_apellido = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nombre y apellido no pueden ir vacíos';
    ELSE
        INSERT INTO pasajeros (nombre, apellido, dni, edad)
        VALUES (p_nombre, p_apellido, p_dni, p_edad);

        SELECT * FROM pasajeros ORDER BY id_pasajero DESC;
    END IF;
END //

CALL insertar_pasajero('Ana','Ruiz',11223344,29);

DELIMITER //

CREATE TRIGGER validar_dni_pasajero
BEFORE INSERT ON pasajeros
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM pasajeros WHERE dni = NEW.dni) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: DNI ya existe';
    END IF;
END;
//

DELIMITER ;

INSERT INTO pasajeros (nombre, apellido, dni, edad)
VALUES ('Juan', 'Perez', 12345678, 25);

DELIMITER //

CREATE TRIGGER validar_una_contratacion
BEFORE INSERT ON contrataciones
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM contrataciones 
        WHERE id_pasajero = NEW.id_pasajero
    ) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: Este pasajero ya tiene una contratacion';
    END IF;
END;
//

DELIMITER ;

INSERT INTO contrataciones (id_pasajero, id_cobertura, id_destino)
VALUES (1, 2, 3);

DELIMITER //

CREATE PROCEDURE insertar_contratacion (
    IN p_id_pasajero INT,
    IN p_id_cobertura INT,
    IN p_id_destino INT
)
BEGIN
    IF EXISTS (SELECT 1 FROM contrataciones WHERE id_pasajero = p_id_pasajero) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Este pasajero ya tiene una contratacion';
    ELSE
        INSERT INTO contrataciones (id_pasajero, id_cobertura, id_destino)
        VALUES (p_id_pasajero, p_id_cobertura, p_id_destino);

        SELECT * FROM contrataciones WHERE id_pasajero = p_id_pasajero;
    END IF;
END //

DELIMITER ;

CALL insertar_contratacion(8, 3, 5);


CREATE VIEW view_coberturas_mas_populares AS
SELECT 
    co.nombre_cobertura,
    COUNT(*) AS total_contrataciones
FROM contrataciones c
INNER JOIN coberturas co ON c.id_cobertura = co.id_cobertura
GROUP BY co.nombre_cobertura
ORDER BY total_contrataciones DESC;

