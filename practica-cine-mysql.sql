CREATE DATABASE IF NOT EXISTS gestion_cine;
USE gestion_cine;

CREATE TABLE tipo_sala (
    id_tipo_sala INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    descripcion TEXT
);

CREATE TABLE cine (
    id_cine INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(255),
    ciudad VARCHAR(100),
    pais VARCHAR(100),
    telefono VARCHAR(20)
);

CREATE TABLE sala (
    id_sala INT PRIMARY KEY AUTO_INCREMENT,
    id_cine INT,
    nombre VARCHAR(50),
    capacidad INT,
    id_tipo_sala INT,
    FOREIGN KEY (id_cine) REFERENCES cine(id_cine),
    FOREIGN KEY (id_tipo_sala) REFERENCES tipo_sala(id_tipo_sala)
);

CREATE TABLE pelicula (
    id_pelicula INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(150) NOT NULL,
    duracion INT,
    genero VARCHAR(50),
    clasificacion_edad VARCHAR(10),
    descripcion TEXT,
    fecha_estreno DATE
);

CREATE TABLE cartelera (
    id_cartelera INT PRIMARY KEY AUTO_INCREMENT,
    id_cine INT,
    fecha_inicio DATE,
    fecha_fin DATE,
    FOREIGN KEY (id_cine) REFERENCES cine(id_cine)
);

CREATE TABLE funcion (
    id_funcion INT PRIMARY KEY AUTO_INCREMENT,
    id_pelicula INT,
    id_sala INT,
    id_cartelera INT,
    fecha DATE,
    hora_inicio TIME,
    hora_fin TIME,
    precio DECIMAL(10,2),
    FOREIGN KEY (id_pelicula) REFERENCES pelicula(id_pelicula),
    FOREIGN KEY (id_sala) REFERENCES sala(id_sala),
    FOREIGN KEY (id_cartelera) REFERENCES cartelera(id_cartelera)
);

CREATE TABLE asiento (
    id_asiento INT PRIMARY KEY AUTO_INCREMENT,
    id_sala INT,
    fila CHAR(1),
    numero INT,
    tipo VARCHAR(50),
    FOREIGN KEY (id_sala) REFERENCES sala(id_sala)
);

CREATE TABLE entrada (
    id_entrada INT PRIMARY KEY AUTO_INCREMENT,
    id_funcion INT,
    id_asiento INT,
    estado ENUM('Disponible', 'Vendido', 'Reservado') DEFAULT 'Disponible',
    precio_final DECIMAL(10,2),
    FOREIGN KEY (id_funcion) REFERENCES funcion(id_funcion),
    FOREIGN KEY (id_asiento) REFERENCES asiento(id_asiento)
);

INSERT INTO tipo_sala (nombre, descripcion) VALUES 
('Tradicional', 'Estandar'), ('3D', '3D Real'), ('IMAX', 'Pantalla Gigante'), ('VIP', 'Luxury');

INSERT INTO cine (nombre, ciudad, pais) VALUES 
('Cine Global San José', 'San José', 'Costa Rica'), ('Cine Global Heredia', 'Heredia', 'Costa Rica');

INSERT INTO sala (id_cine, nombre, capacidad, id_tipo_sala) VALUES 
(1, 'Sala A1', 50, 1), (1, 'Sala B2 VIP', 20, 4), (2, 'Sala IMAX 1', 100, 3);

INSERT INTO pelicula (titulo, duracion, genero, clasificacion_edad) VALUES 
('Batman 2026', 150, 'Accion', '15+'), ('Minions Revenge', 90, 'Animacion', 'TP');

INSERT INTO cartelera (id_cine, fecha_inicio, fecha_fin) VALUES (1, '2026-05-01', '2026-05-31');

CREATE VIEW vista_cartelera_activa AS
SELECT f.id_funcion, p.titulo, s.nombre AS sala, f.fecha, f.hora_inicio, f.precio
FROM funcion f
JOIN pelicula p ON f.id_pelicula = p.id_pelicula
JOIN sala s ON f.id_sala = s.id_sala;

CREATE VIEW vista_disponibilidad AS
SELECT id_entrada, id_funcion, estado FROM entrada WHERE estado = 'Disponible';

DELIMITER //
CREATE PROCEDURE sp_crear_funcion(
    IN p_pelicula INT, IN p_sala INT, IN p_cartelera INT, 
    IN p_fecha DATE, IN p_hora TIME, IN p_precio DECIMAL(10,2)
)
BEGIN
    INSERT INTO funcion (id_pelicula, id_sala, id_cartelera, fecha, hora_inicio, precio)
    VALUES (p_pelicula, p_sala, p_cartelera, p_fecha, p_hora, p_precio);
END //

CREATE PROCEDURE sp_vender_entrada(IN p_id_entrada INT)
BEGIN
    UPDATE entrada SET estado = 'Vendido' WHERE id_entrada = p_id_entrada;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tg_precio_positivo
BEFORE INSERT ON funcion
FOR EACH ROW
BEGIN
    IF NEW.precio < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Precio no puede ser negativo';
    END IF;
END //

CREATE TRIGGER tg_auditoria_entrada
BEFORE UPDATE ON entrada
FOR EACH ROW
BEGIN
    IF OLD.estado = 'Vendido' AND NEW.estado = 'Disponible' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede cancelar una venta ya procesada';
    END IF;
END //
DELIMITER ;