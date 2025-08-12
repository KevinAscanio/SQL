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
(1, 1, 2),
(2, 2, 7),
(2, 5, 1),
(3, 4, 3),
(3, 1, 6),
(4, 3, 8),
(4, 2, 4),
(5, 5, 2),
(5, 4, 7),
(6, 1, 3),
(7, 2, 6);

SELECT * FROM contrataciones;

CREATE VIEW view_clientes AS SELECT nombre, apellido FROM travelmanager.pasajeros;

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