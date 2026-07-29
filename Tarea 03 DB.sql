-- =============================================================================
-- FASE 1: DCL Y SEGURIDAD
-- NOTA IMPORTANTE: Este bloque inicial debe ejecutarse exclusivamente 
-- conectado como el usuario Administrador ('sa').
-- =============================================================================
-- 1. Crear la base de datos
CREATE DATABASE TechInventoryDB;
GO

USE TechInventoryDB;
GO

-- 2. Crear el Login con una contraseña segura
CREATE LOGIN Dev_Inventario WITH PASSWORD = 'Password_Fuerte2026!';
GO

-- 3. Crear el usuario
CREATE USER Dev_Inventario FOR LOGIN Dev_Inventario;
GO

-- 4. Asignarle el rol de propietario sobre esta BD
ALTER ROLE db_owner ADD MEMBER Dev_Inventario;
GO


-- =============================================================================
-- FASE 2: DDL Y ESTRUCTURACIÓN (Ejecutar como Dev_Inventario)
-- Creación del esquema relacional del backend de inventario.
-- =============================================================================
USE TechInventoryDB;
GO

-- 1. Crear la tabla de categorías
CREATE TABLE Cat_Categorias(
	IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
	NombreCategoria VARCHAR(50) NOT NULL
);
GO

-- 2. Crear la tabla para producto
CREATE TABLE Productos(
	IdProducto INT IDENTITY(1,1) PRIMARY KEY,
	Descripcion VARCHAR(150) NOT NULL,
	Precio DECIMAL(10, 2) NOT NULL,
	Stock INT NOT NULL,
	Estado VARCHAR(20) DEFAULT 'Activo',
	FechaIngreso DATETIME DEFAULT GETDATE()
);
GO


-- =============================================================================
-- FASE 3: TRANSACCIONES DML (PRUEBAS ACID)
-- Demostración de las propiedades de Atomicidad e Integridad mediante
-- control explícito de transacciones (BEGIN TRAN, ROLLBACK, COMMIT).
-- =============================================================================
-- 1. Fallo Intencional (RollBack)
-- ABRIR TRANSACCIÓN
BEGIN TRANSACTION

	--Inserciones válidas
	INSERT INTO Cat_Categorias (NombreCategoria) VALUES ('Laptops');
	INSERT INTO Cat_Categorias (NombreCategoria) VALUES ('Periféricos');
	
	-- Inserción fallidda intencioanl (Cadena excede 50 caracteres)
	INSERT INTO Cat_Categorias (NombreCategoria) 
	VALUES ('Este es un texto demasiado largo para que pueda superar el límite permitido por este campo');
	
-- Sí ocurre un error, revertimos todo
ROLLBACK TRANSACTION;
GO

-- Verificación: La tabla DEBE estar completamente vacía
SELECT * FROM Cat_Categorias;


-- 2. Inserción Exitosa (Commit)
BEGIN TRANSACTION;
	INSERT INTO Cat_Categorias (NombreCategoria) VALUES ('Laptops');
	INSERT INTO Cat_Categorias (NombreCategoria) VALUES ('Periféricos');
	INSERT INTO Cat_Categorias (NombreCategoria) VALUES ('Redes');

--Confirmamos los cambios de manera permanente
COMMIT TRANSACTION;


--Verificación: Deben visualizarse los 3 registros con IDs 1, 2 y 3
SELECT * FROM Cat_Categorias;
	



-- =============================================================================
-- FASE 4: CONTROL DE SALTOS NUMÉRICOS (IDENTITY) Y REAJUSTE CON DBCC CHECKIDENT
-- =============================================================================

-- Esto provocará un ERROR de restricción NOT NULL
INSERT INTO Productos(Precio, Stock)
VALUES (1500.00, 10);
GO

-- Insertamos un registro correcto
INSERT INTO Productos (Descripcion, Precio, Stock)
VALUES ('Monitor 24 pulgadas', 1500.00, 10);

-- Veremos que IDProducto es 2 en lugar de 1
SELECT * FROM Productos;


--CORREGIMOS LA SEMILLA DE IDENTIDAD CON DBCC CHECKIDENT
-- 1. Eliminamos el registro desfasado
DELETE FROM Productos WHERE IdProducto = 2;

-- 2. Reajustamos la semilla (RESED) a 0 para que el próximo registro sea el ID 1
DBCC CHECKIDENT ('Productos', RESEED, 0);


-- INSERTAMOS NUEVOS PRODUCTOS Y COMPROBAR NUMERACIÓN CORRELATIVA
INSERT INTO Productos (Descripcion, Precio, Stock) VALUES ('Monitor 24 pulgadas', 1500.00, 10);
INSERT INTO Productos (Descripcion, Precio, Stock) VALUES ('Teclado Mecánico', 350.00, 25);
INSERT INTO Productos (Descripcion, Precio, Stock) VALUES ('Router Wi-Fi 6', 850.00, 15);

-- Verificación: Los IDs deben ser 1, 2 y 3 secuencialmente
SELECT * FROM Productos;



-- =============================================================================
-- FASE 5: ACTUALIZACIÓN Y ELIMINACIÓN
-- =============================================================================

-- 1. UPDATE Masivo: Incrementar precios un 5% (multiplicar por 1.05)
BEGIN TRANSACTION;

	UPDATE Productos
	SET Precio = Precio * 1.05;
	
COMMIT TRANSACTION;

-- 2. DELETE: Eliminar un producot específico
BEGIN TRANSACTION;
	
	DELETE FROM Productos 
	WHERE IdProducto = 2;
	
COMMIT TRANSACTION;

-- Verificación Final
SELECT * FROM Productos;



















