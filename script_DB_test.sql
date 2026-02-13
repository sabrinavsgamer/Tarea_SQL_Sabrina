USE Sabrina_DB;
GO

-- 1. Limpiamos ventas previas para no duplicar si lo corres varias veces
DELETE FROM Detalle_Venta;
DELETE FROM Ventas;
DBCC CHECKIDENT ('Ventas', RESEED, 0);
DBCC CHECKIDENT ('Detalle_Venta', RESEED, 0);
GO

-- 2. Insertamos 250 ventas automáticamente
DECLARE @i INT = 1;
WHILE @i <= 250
BEGIN
    INSERT INTO Ventas (Fecha, Total)
    VALUES (DATEADD(DAY, -@i, GETDATE()), ABS(CHECKSUM(NEWID()) % 1000) + 50);
    
    -- Insertamos el detalle para que cada venta tenga un producto (ID entre 1 y 250)
    INSERT INTO Detalle_Venta (ID_Venta, ID_Producto, Cantidad)
    VALUES (@i, ABS(CHECKSUM(NEWID()) % 250) + 1, ABS(CHECKSUM(NEWID()) % 5) + 1);
    
    SET @i = @i + 1;
END
GO

-- 3. Insertamos el Detalle de las Ventas (Relacionando con los Productos)
-- Aquí es donde ocurre la "magia" de la relación que pidió el profe
INSERT INTO Detalle_Venta (ID_Venta, ID_Producto, Cantidad) VALUES 
(1, 1, 2),  -- Venta 1 compró 2 Coca Colas
(1, 2, 1),  -- Venta 1 compró 1 Papas Sabritas
(2, 5, 1),  -- Venta 2 compró 1 Pan Blanco
(3, 100, 1),-- Venta 3 compró 1 Aluminio
(3, 25, 2), -- Venta 3 compró 2 Pinol
(4, 3, 3),  -- Venta 4 compró 3 Gansitos
(5, 150, 1);-- Venta 5 compró 1 Fórmula Enfamil
GO

-- 4. REPORTE FINAL (Lo que le vas a mostrar al Profe en pantalla)
-- Esta consulta une las 3 tablas para mostrar qué se vendió, quién y cuánto
SELECT 
    V.ID_Venta, 
    V.Fecha, 
    P.Nombre_Producto, 
    D.Cantidad, 
    P.Precio,
    (D.Cantidad * P.Precio) AS Subtotal
FROM Ventas V
JOIN Detalle_Venta D ON V.ID_Venta = D.ID_Venta
JOIN Productos P ON D.ID_Producto = P.ID_Producto;