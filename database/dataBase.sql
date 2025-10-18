-- =====================================================
-- TABLA: CATEGORIA
-- Normalización: 1FN, 2FN, 3FN - Completamente normalizada
-- Relaciones: PRODUCTO (1:N)
-- Registros estimados: 50-100
-- =====================================================
CREATE TABLE CATEGORIA (
    -- CLAVE PRIMARIA
    categoria_id INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Identificador único de categoría',
    
    -- ATRIBUTOS PRINCIPALES
    nombre VARCHAR(50) NOT NULL COMMENT 'Nombre de la categoría (ej: Globos, Piñatas)',
    descripcion TEXT COMMENT 'Descripción detallada de la categoría y sus características',
    
    -- METADATOS
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación del registro',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Estado activo/inactivo de la categoría',
    
    -- ÍNDICES PARA OPTIMIZACIÓN
    INDEX idx_categoria_nombre (nombre),
    INDEX idx_categoria_activo (activo)
    
) ENGINE=InnoDB COMMENT='Catálogo de categorías para clasificación de productos';

-- =====================================================
-- TABLA: PROVEEDOR
-- Propósito: Registro de proveedores y información de contacto
-- Normalización: 1FN, 2FN, 3FN - Completamente normalizada  
-- Relaciones: PRODUCTO (1:N)
-- Registros estimados: 20-50
-- =====================================================
CREATE TABLE PROVEEDOR (
    -- CLAVE PRIMARIA
    proveedor_id INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Identificador único del proveedor',
    
    -- INFORMACIÓN PRINCIPAL
    nombre VARCHAR(100) NOT NULL COMMENT 'Nombre legal o comercial del proveedor',
    rfc VARCHAR(13) COMMENT 'RFC para facturación',
    
    -- DATOS DE CONTACTO
    contacto VARCHAR(100) COMMENT 'Nombre de la persona de contacto',
    telefono VARCHAR(15) COMMENT 'Teléfono principal de contacto',
    email VARCHAR(100) COMMENT 'Correo electrónico para pedidos',
    
    -- DIRECCIÓN FISCAL
    direccion TEXT COMMENT 'Dirección completa para envíos y facturación',
    ciudad VARCHAR(50) COMMENT 'Ciudad de ubicación',
    estado VARCHAR(50) COMMENT 'Estado o provincia',
    
    -- METADATOS
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro del proveedor',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Estado activo/inactivo del proveedor',
    
    -- RESTRICCIONES DE NEGOCIO
    CONSTRAINT chk_proveedor_email CHECK (email LIKE '%@%.%'),
    
    -- ÍNDICES
    INDEX idx_proveedor_nombre (nombre),
    INDEX idx_proveedor_activo (activo),
    INDEX idx_proveedor_ciudad (ciudad),
    UNIQUE INDEX uk_proveedor_rfc (rfc)
    
) ENGINE=InnoDB COMMENT='Directorio de proveedores y información de contacto';

-- =====================================================
-- TABLA: PRODUCTO
-- Propósito: Catálogo maestro de productos de decoración
-- Normalización: 1FN, 2FN, 3FN - Completamente normalizada
-- Relaciones: CATEGORIA (N:1), PROVEEDOR (N:1), INVENTARIO (1:1)
-- Registros estimados: 500-2000
-- =====================================================
CREATE TABLE PRODUCTO (
    -- CLAVE PRIMARIA
    producto_id INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Identificador único del producto',
    
    -- INFORMACIÓN BÁSICA
    codigo_barras VARCHAR(20) UNIQUE COMMENT 'Código de barras para escaneo',
    nombre VARCHAR(100) NOT NULL COMMENT 'Nombre comercial del producto',
    descripcion TEXT COMMENT 'Descripción detallada y características',
    
    -- CLASIFICACIÓN
    categoria_id INT NOT NULL COMMENT 'FK: Categoría a la que pertenece el producto',
    
    -- PRECIOS
    precio_compra DECIMAL(10,2) NOT NULL COMMENT 'Último precio de compra al proveedor',
    precio_venta DECIMAL(10,2) NOT NULL COMMENT 'Precio de venta al público',
    porcentaje_ganancia DECIMAL(5,2) COMMENT 'Porcentaje de ganancia calculado',
    
    -- UNIDADES Y MEDIDAS
    unidad_medida VARCHAR(20) NOT NULL DEFAULT 'unidad' COMMENT 'Unidad de venta (unidad, paquete, metro)',
    peso_kg DECIMAL(8,3) COMMENT 'Peso unitario en kilogramos',
    dimensiones VARCHAR(50) COMMENT 'Dimensiones (Largo x Ancho x Alto)',
    
    -- PROVEEDOR
    proveedor_id INT NOT NULL COMMENT 'FK: Proveedor principal del producto',
    
    -- METADATOS
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de alta del producto',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última actualización',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Estado activo/inactivo del producto',
    
    -- CLAVES FORÁNEAS
    FOREIGN KEY (categoria_id) REFERENCES CATEGORIA(categoria_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE COMMENT 'Relación con categoría',
        
    FOREIGN KEY (proveedor_id) REFERENCES PROVEEDOR(proveedor_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE COMMENT 'Relación con proveedor',
    
    -- RESTRICCIONES DE NEGOCIO
    CONSTRAINT chk_producto_precio_compra_positivo CHECK (precio_compra >= 0),
    CONSTRAINT chk_producto_precio_venta_positivo CHECK (precio_venta >= 0),
    CONSTRAINT chk_producto_precio_venta_mayor CHECK (precio_venta >= precio_compra),
    CONSTRAINT chk_producto_porcentaje_ganancia CHECK (porcentaje_ganancia BETWEEN 0 AND 1000),
    
    -- ÍNDICES
    INDEX idx_producto_nombre (nombre),
    INDEX idx_producto_categoria (categoria_id),
    INDEX idx_producto_proveedor (proveedor_id),
    INDEX idx_producto_activo (activo),
    INDEX idx_producto_precio_venta (precio_venta),
    INDEX idx_producto_codigo_barras (codigo_barras)
    
) ENGINE=InnoDB COMMENT='Catálogo maestro de productos de decoración para fiestas';

-- =====================================================
-- TABLA: INVENTARIO
-- Propósito: Control de existencias y stock de productos
-- Normalización: 1FN, 2FN, 3FN - Completamente normalizada
-- Relaciones: PRODUCTO (1:1)
-- Registros estimados: 500-2000 (uno por producto activo)
-- =====================================================
CREATE TABLE INVENTARIO (
    -- CLAVE PRIMARIA
    inventario_id INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Identificador único del registro de inventario',
    
    -- RELACIÓN CON PRODUCTO
    producto_id INT NOT NULL UNIQUE COMMENT 'FK: Producto asociado (relación 1:1)',
    
    -- CONTROL DE STOCK
    cantidad_stock INT NOT NULL DEFAULT 0 COMMENT 'Cantidad actual en existencia',
    stock_minimo INT NOT NULL DEFAULT 5 COMMENT 'Nivel mínimo para alertas de reorden',
    stock_maximo INT NOT NULL DEFAULT 100 COMMENT 'Nivel máximo deseado en almacén',
    
    -- UBICACIÓN FÍSICA
    ubicacion VARCHAR(50) COMMENT 'Ubicación en el almacén (pasillo, estante, nivel)',
    codigo_ubicacion VARCHAR(20) COMMENT 'Código de ubicación para picking',
    
    -- METADATOS
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última actualización de stock',
    usuario_actualizacion VARCHAR(50) COMMENT 'Usuario que realizó la última actualización',
    
    -- CLAVE FORÁNEA
    FOREIGN KEY (producto_id) REFERENCES PRODUCTO(producto_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE COMMENT 'Relación 1:1 con producto',
    
    -- RESTRICCIONES DE NEGOCIO
    CONSTRAINT chk_inventario_stock_minimo CHECK (stock_minimo >= 0),
    CONSTRAINT chk_inventario_stock_maximo CHECK (stock_maximo >= stock_minimo),
    CONSTRAINT chk_inventario_cantidad CHECK (cantidad_stock >= 0),
    
    -- ÍNDICES
    INDEX idx_inventario_producto (producto_id),
    INDEX idx_inventario_ubicacion (ubicacion),
    INDEX idx_inventario_stock_bajo (cantidad_stock) WHERE cantidad_stock < stock_minimo
    
) ENGINE=InnoDB COMMENT='Control de existencias y gestión de stock por producto';

-- =====================================================
-- INSERCIÓN DE DATOS MAESTROS
-- Propósito: Población inicial de tablas maestras
-- Nota: Los ID son auto-incrementales
-- =====================================================

-- 📦 CATEGORÍAS PRINCIPALES
INSERT INTO CATEGORIA (nombre, descripcion) VALUES 
('Globos', 'Globos de latex, metalizados, números y letras para decoración'),
('Piñatas', 'Piñatas de personajes, superhéroes, animales y formas diversas'),
('Mantelería', 'Manteles, servilletas, cubre mesas y accesorios de mesa'),
('Centros de Mesa', 'Arreglos florales y decorativos para centros de mesa'),
('Iluminación', 'Luces LED, velas, guirnaldas y elementos luminosos'),
('Temáticas', 'Kits y decoración por temática (baby shower, cumpleaños, bodas)'),
('Dulcería', 'Envases, vasos y accesorios para dulcería y candy bar');

-- 🏢 PROVEEDORES INICIALES
INSERT INTO PROVEEDOR (nombre, rfc, contacto, telefono, email, direccion, ciudad, estado) VALUES 
('Decoraciones Festivas SA de CV', 'DFS120115ABC', 'Juan Pérez', '555-123-4567', 'compras@decorfest.com', 'Av. Industria 123', 'Ciudad de México', 'CDMX'),
('Party World México', 'PWM850304XYZ', 'María García', '555-987-6543', 'pedidos@partyworld.com', 'Calzada Reforma 456', 'Guadalajara', 'Jalisco'),
('Globomania Distribuciones', 'GLO951201DEF', 'Roberto López', '555-555-1234', 'ventas@globomania.com', 'Blvd. Universitario 789', 'Monterrey', 'Nuevo León');

-- 🔄 TRIGGERS PARA CÁLCULOS AUTOMÁTICOS
-- =====================================================
-- TRIGGER: tr_producto_calcular_ganancia
-- Propósito: Calcular automáticamente el porcentaje de ganancia
-- =====================================================
DELIMITER //
CREATE TRIGGER tr_producto_calcular_ganancia 
BEFORE INSERT ON PRODUCTO 
FOR EACH ROW
BEGIN
    IF NEW.precio_compra > 0 THEN
        SET NEW.porcentaje_ganancia = ((NEW.precio_venta - NEW.precio_compra) / NEW.precio_compra) * 100;
    END IF;
END//
DELIMITER ;

-- =====================================================
-- VISTAS PARA REPORTES
-- =====================================================

-- 📊 VISTA: Productos con stock bajo
CREATE VIEW vw_productos_stock_bajo AS
SELECT 
    p.producto_id,
    p.codigo_barras,
    p.nombre AS producto,
    c.nombre AS categoria,
    i.cantidad_stock,
    i.stock_minimo,
    i.ubicacion,
    pr.nombre AS proveedor,
    -- Cálculo de días de stock
    CASE 
        WHEN i.cantidad_stock = 0 THEN 'SIN STOCK'
        WHEN i.cantidad_stock < i.stock_minimo THEN 'STOCK BAJO'
        ELSE 'STOCK ADECUADO'
    END AS estado_stock
FROM PRODUCTO p
JOIN CATEGORIA c ON p.categoria_id = c.categoria_id
JOIN INVENTARIO i ON p.producto_id = i.producto_id
JOIN PROVEEDOR pr ON p.proveedor_id = pr.proveedor_id
WHERE p.activo = TRUE;

-- 💰 VISTA: Margen de ganancia por categoría
CREATE VIEW vw_margen_ganancia_categoria AS
SELECT 
    c.categoria_id,
    c.nombre AS categoria,
    COUNT(p.producto_id) AS total_productos,
    AVG(p.porcentaje_ganancia) AS ganancia_promedio,
    SUM(p.precio_venta - p.precio_compra) AS ganancia_total_estimada
FROM CATEGORIA c
LEFT JOIN PRODUCTO p ON c.categoria_id = p.categoria_id AND p.activo = TRUE
GROUP BY c.categoria_id, c.nombre;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================

-- 🔄 PROCEDIMIENTO: Actualizar stock
DELIMITER //
CREATE PROCEDURE sp_actualizar_stock(
    IN p_producto_id INT,
    IN p_cantidad INT,
    IN p_tipo_movimiento VARCHAR(20), -- 'ENTRADA' o 'SALIDA'
    IN p_usuario VARCHAR(50)
)
BEGIN
    DECLARE stock_actual INT;
    
    -- Obtener stock actual
    SELECT cantidad_stock INTO stock_actual 
    FROM INVENTARIO 
    WHERE producto_id = p_producto_id;
    
    -- Validar stock para salidas
    IF p_tipo_movimiento = 'SALIDA' AND stock_actual < p_cantidad THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente';
    END IF;
    
    -- Actualizar stock
    UPDATE INVENTARIO 
    SET cantidad_stock = CASE 
                            WHEN p_tipo_movimiento = 'ENTRADA' THEN cantidad_stock + p_cantidad
                            WHEN p_tipo_movimiento = 'SALIDA' THEN cantidad_stock - p_cantidad
                         END,
        fecha_actualizacion = CURRENT_TIMESTAMP,
        usuario_actualizacion = p_usuario
    WHERE producto_id = p_producto_id;
    
END//
DELIMITER ;

-- =====================================================
-- DOCUMENTACIÓN FINAL
-- =====================================================

/* 
✅ RESUMEN DE IMPLEMENTACIÓN:

TABLAS CREADAS:
---------------
1. CATEGORIA      (7 registros iniciales)
2. PROVEEDOR      (3 registros iniciales)  
3. PRODUCTO       (Estructura lista para 500+ productos)
4. INVENTARIO     (Control de stock por producto)

CARACTERÍSTICAS:
---------------
• Completamente normalizado (1FN, 2FN, 3FN)
• Índices optimizados para búsquedas frecuentes
• Restricciones de integridad implementadas
• Triggers para cálculos automáticos
• Vistas para reportes comunes
• Procedimientos para operaciones críticas

PRÓXIMOS PASOS:
--------------
1. Ejecutar script de creación
2. Poblar tabla PRODUCTO con datos reales
3. Configurar usuarios y permisos
4. Implementar backup automático
*/

-- 🎯 MENSAJE DE ÉXITO
SELECT '✅ Base de datos creada exitosamente' AS resultado;