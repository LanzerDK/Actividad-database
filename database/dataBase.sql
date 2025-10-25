/*Análisis de Requerimientos - Simulación de Entrevista

Programador(Yo): Buenos días, necesitamos diseñar una base de datos para su emprendimiento 
de decoración de fiestas. ¿Podría contarme sobre su negocio?

Cliente: Claro, somos "BET-EL CREATIVA", nos especializamos en decoración para eventos. 
Tenemos productos físicos como globos, manteles, centros de mesa, y también servicios como diseño temático y asesoría. 
Atendemos tanto a clientes Naturales como a empresas.

Programador(Yo): ¿Qué tipos de información necesita gestionar?

Cliente:
Catálogo de productos con diferentes categorías.
Control de inventario y precios.
Clientes (personas y empresas).
Pedidos y facturación.
Proveedores.
Imágenes y contenido multimedia de productos.
Reseñas y calificaciones.
Diferentes tipos de eventos (bodas, cumpleaños, corporativos).

Programador(Yo): ¿Necesita algún tipo de relación especial entre los datos?

Cliente: Sí, por ejemplo:
Un producto puede tener múltiples imágenes
Un cliente puede ser persona natural o empresa
Los productos pueden tener diferentes variantes (colores, tamaños)
Un pedido puede contener productos y servicios

*/

-- Documentacion de la base de datos 

-- Tabla de los Usuarios

CREATE TABLE users ( -- linea de codigo para crear la tabla en la base de datos
    id INT PRIMARY KEY AUTO_INCREMENT, -- Indentificador unico("de tipo entero") de la tabla users("Siempre se coloca")
    email VARCHAR(255) UNIQUE NOT NULL, -- Email ("Tipo texto Variable con un limite de 255")con Caracter Unico y Obligatorio para el login, de esta manera me aseguro de no tener Correo repetidos
    password_hash VARCHAR(255) NOT NULL, -- Para una mejor seguridad se usa un Hash("de tipo texto variable") que almacena la contraseña encriptada,("Es el mas facil de hacer y es seguro")
    role ENUM('admin', 'manager', 'staff') DEFAULT 'staff', -- Guardo el rol que va a cumplir el usuario, es de de caracter ENUM lo utilice ya que es ("Tipo enumerado que solo permite valores predefinidos"), en este caso los nuevos usuarios sera siempre personal(trabajadores)
    is_active BOOLEAN DEFAULT TRUE, -- Es de "tipo Logico de verdad o falso es decir 1 o 0" el cual tiene un defecto de verdadero("1"), lo elegi ya que Permite desactivar usuarios sin eliminarlos (borrado lógico)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Para un mejor control ya que registra cuando se creo el usuario, Almacenando automaticamente las fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP -- para una gestion mas empresarial, se utiliza para registrar la última modificación del usuario. ("ON UPDATE CURRENT_TIMESTAMP": Se actualiza automáticamente al modificar el registro) // lo utilice ya que investigando encontre que se debe de tener registro de cada modificacion que cualquier usuario haga 
) ENGINE=InnoDB; -- Especifico el motor de almacenamiento que este caso es "InnoDB", lo utilizo por para una buena practica, y ya que utilizo software desactualizado y asi Garantizo el motor correcto en cualquier entorno 

-- Tabla de categorías de productos
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla categories
    name VARCHAR(100) NOT NULL, -- Nombre de la categoria("Tipo texto Variable con un limite de 100") caracter Obligatorio
    description TEXT, -- Descripcion detallada de la categoria ("tipo Texto")  
    parent_id INT NULL, --  Es para la Referencia a la categoría padre (para crear subcategorías)("tipo entero") util para guardar el ID de otra categoría. // lo utilice para una Jerarquía de categorías mas facil de manejar y tener un mejor control
    is_active BOOLEAN DEFAULT TRUE, -- Es de "tipo Logico de verdad o falso es decir 1 o 0" el cual tiene un defecto de verdadero("1"), lo elegi ya que Permite desactivar categorias sin eliminarlos (borrado lógico)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Para un mejor control ya que registra cuando se creo el usuario, Almacenando automaticamente las fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP -- para una gestion mas empresarial, se utiliza para registrar la última modificación dela categoria . ("ON UPDATE CURRENT_TIMESTAMP": Se actualiza automáticamente al modificar el registro)
    
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL, -- Defino que parent_id es una clave foránea el cual Hace referencia al campo id de esta misma tabla (relación reflexiva), si hay un error y se elimina la categoría padre, "parent_id" se establece a NULL (no se eliminan las subcategorías)
    INDEX idx_parent_id (parent_id), 
    INDEX idx_is_active (is_active)-- Ambos "INDEX" los hice para hacer una busqueda mucho mas rapida ya que si existen mas de una Categoria (ejemplo mas de "100") la busqueda sera mas lenta ya que MySQL leera todas las categorias existente // Lo utilice por Recomendacion de un compañero
) ENGINE=InnoDB;

-- Tabla de proveedores
CREATE TABLE suppliers (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla suppliers
    name VARCHAR(255) NOT NULL, -- Nombre del proveedor ("Tipo texto Variable con un limite de 255") caracter Obligatorio
    contact_email VARCHAR(255), -- Email de contacto del proveedor ("Tipo texto Variable con un limite de 255")
    contact_phone VARCHAR(20), -- Teléfono de contacto del proveedor ("Tipo texto Variable con un limite de 20")
    address TEXT, -- Dirección física del proveedor ("tipo Texto")
    tax_id VARCHAR(50), -- Número de identificación fiscal del proveedor ("Tipo texto Variable con un limite de 50")
    is_active BOOLEAN DEFAULT TRUE, -- Es de "tipo Logico de verdad o falso" el cual tiene un defecto de verdadero("1"), Permite desactivar proveedores sin eliminarlos (borrado lógico)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el proveedor, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del proveedor. Se actualiza automáticamente al modificar el registro
    
    INDEX idx_name (name), -- Índice para búsquedas rápidas por nombre del proveedor
    INDEX idx_is_active (is_active) -- Índice para filtrar proveedores activos/inactivos rápidamente
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES 1 A 1
-- =============================================

-- Tabla de configuración del sistema (1:1 implícita con users para admin)
CREATE TABLE system_settings (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla system_settings
    store_name VARCHAR(255) NOT NULL DEFAULT 'datebase', -- Nombre de la tienda ("Tipo texto Variable con un limite de 255") con valor por defecto 'datebase'
    store_email VARCHAR(255) NOT NULL, -- Email principal de la tienda ("Tipo texto Variable con un limite de 255") caracter Obligatorio
    store_phone VARCHAR(20), -- Teléfono de la tienda ("Tipo texto Variable con un limite de 20")
    tax_rate DECIMAL(5,2) DEFAULT 0.00, -- Tasa de impuestos aplicable ("Tipo decimal con 5 digitos en total y 2 decimales") con valor por defecto 0.00
    currency VARCHAR(10) DEFAULT 'USD', -- Moneda principal del sistema ("Tipo texto Variable con un limite de 10") con valor por defecto 'USD'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó la configuración, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP -- Registra la última modificación de la configuración. Se actualiza automáticamente al modificar el registro
) ENGINE=InnoDB;

-- Perfil de administrador (1:1 con users)
CREATE TABLE admin_profiles (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla admin_profiles
    user_id INT UNIQUE NOT NULL, -- Referencia única al usuario administrador ("tipo entero") caracter Obligatorio y No repetible
    first_name VARCHAR(100) NOT NULL, -- Nombre del administrador ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    last_name VARCHAR(100) NOT NULL, -- Apellido del administrador ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    phone VARCHAR(20), -- Teléfono del administrador ("Tipo texto Variable con un limite de 20")
    avatar_url VARCHAR(500), -- URL de la imagen de perfil del administrador ("Tipo texto Variable con un limite de 500")
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE, -- Clave foránea que referencia al usuario. Si se elimina el usuario, se elimina automáticamente su perfil
    INDEX idx_user_id (user_id) -- Índice para búsquedas rápidas por user_id
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES N A 1
-- =============================================

-- Tabla de productos
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla products
    name VARCHAR(255) NOT NULL, -- Nombre del producto ("Tipo texto Variable con un limite de 255") caracter Obligatorio
    description TEXT, -- Descripción detallada del producto ("tipo Texto")
    sku VARCHAR(100) UNIQUE NOT NULL, -- Código único de identificación del producto ("Tipo texto Variable con un limite de 100") caracter Unico y Obligatorio
    category_id INT NOT NULL, -- Referencia a la categoría del producto ("tipo entero") caracter Obligatorio
    supplier_id INT NOT NULL, -- Referencia al proveedor del producto ("tipo entero") caracter Obligatorio
    base_price DECIMAL(10,2) NOT NULL, -- Precio base del producto ("Tipo decimal con 10 digitos en total y 2 decimales") caracter Obligatorio
    sale_price DECIMAL(10,2) NULL, -- Precio de venta del producto (puede ser nulo para productos sin descuento)
    cost_price DECIMAL(10,2) NOT NULL, -- Precio de costo del producto ("Tipo decimal con 10 digitos en total y 2 decimales") caracter Obligatorio
    stock_quantity INT DEFAULT 0, -- Cantidad actual en inventario ("tipo entero") con valor por defecto 0
    min_stock_level INT DEFAULT 5, -- Nivel mínimo de stock para alertas ("tipo entero") con valor por defecto 5
    is_active BOOLEAN DEFAULT TRUE, -- Es de "tipo Logico de verdad o falso" el cual tiene un defecto de verdadero("1"), Permite desactivar productos sin eliminarlos (borrado lógico)
    is_featured BOOLEAN DEFAULT FALSE, -- Es de "tipo Logico de verdad o falso" el cual tiene un defecto de falso("0"), Indica si el producto es destacado
    weight_grams DECIMAL(8,2), -- Peso del producto en gramos ("Tipo decimal con 8 digitos en total y 2 decimales")
    dimensions VARCHAR(100), -- Dimensiones del producto en formato "LxAxH" en cm ("Tipo texto Variable con un limite de 100")
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el producto, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del producto. Se actualiza automáticamente al modificar el registro
    
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT, -- Clave foránea que referencia la categoría. No permite eliminar categorías con productos asociados
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE RESTRICT, -- Clave foránea que referencia al proveedor. No permite eliminar proveedores con productos asociados
    INDEX idx_category_id (category_id), -- Índice para búsquedas rápidas por categoría
    INDEX idx_supplier_id (supplier_id), -- Índice para búsquedas rápidas por proveedor
    INDEX idx_sku (sku), -- Índice para búsquedas rápidas por SKU
    INDEX idx_is_active (is_active), -- Índice para filtrar productos activos/inactivos rápidamente
    INDEX idx_is_featured (is_featured) -- Índice para filtrar productos destacados rápidamente
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES N A N
-- =============================================

-- Tabla de tags/etiquetas
CREATE TABLE tags (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla tags
    name VARCHAR(50) UNIQUE NOT NULL, -- Nombre del tag ("Tipo texto Variable con un limite de 50") caracter Unico y Obligatorio
    color VARCHAR(7) DEFAULT '#6B7280', -- Color del tag en formato HEX ("Tipo texto Variable con un limite de 7") con valor por defecto gris
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el tag, almacenando automáticamente la fecha y hora actual
    
    INDEX idx_name (name) -- Índice para búsquedas rápidas por nombre del tag
) ENGINE=InnoDB;

-- Tabla intermedia para productos y tags (N:N)
CREATE TABLE product_tags (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla product_tags
    product_id INT NOT NULL, -- Referencia al producto ("tipo entero") caracter Obligatorio
    tag_id INT NOT NULL, -- Referencia al tag ("tipo entero") caracter Obligatorio
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó la relación, almacenando automáticamente la fecha y hora actual
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE, -- Clave foránea que referencia al producto. Si se elimina el producto, se eliminan automáticamente sus relaciones con tags
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE, -- Clave foránea que referencia al tag. Si se elimina el tag, se eliminan automáticamente sus relaciones con productos
    UNIQUE KEY unique_product_tag (product_id, tag_id), -- Restricción única para evitar relaciones duplicadas entre producto y tag
    INDEX idx_product_id (product_id), -- Índice para búsquedas rápidas por producto
    INDEX idx_tag_id (tag_id) -- Índice para búsquedas rápidas por tag
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES 1 A 1 POLIMÓRFICAS
-- =============================================

-- Tabla para metadatos polimórficos
CREATE TABLE metadata (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla metadata
    metadatable_type VARCHAR(50) NOT NULL, -- Tipo de entidad asociada ('product', 'category', 'supplier') ("Tipo texto Variable con un limite de 50") caracter Obligatorio
    metadatable_id INT NOT NULL, -- ID de la entidad asociada ("tipo entero") caracter Obligatorio
    meta_key VARCHAR(100) NOT NULL, -- Clave del metadato ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    meta_value TEXT NOT NULL, -- Valor del metadato ("tipo Texto") caracter Obligatorio
    data_type ENUM('string', 'integer', 'decimal', 'boolean', 'json') DEFAULT 'string', -- Tipo de dato del valor almacenado ("Tipo enumerado") con valor por defecto 'string'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el metadato, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del metadato. Se actualiza automáticamente al modificar el registro
    
    UNIQUE KEY unique_metadatable (metadatable_type, metadatable_id, meta_key), -- Restricción única para evitar metadatos duplicados en la misma entidad
    INDEX idx_metadatable (metadatable_type, metadatable_id), -- Índice para búsquedas rápidas por entidad asociada
    INDEX idx_meta_key (meta_key) -- Índice para búsquedas rápidas por clave de metadato
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES N A 1 POLIMÓRFICAS
-- =============================================

-- Tabla para archivos multimedia polimórficos
CREATE TABLE media (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla media
    mediable_type VARCHAR(50) NOT NULL, -- Tipo de entidad asociada ('product', 'category', 'user') ("Tipo texto Variable con un limite de 50") caracter Obligatorio
    mediable_id INT NOT NULL, -- ID de la entidad asociada ("tipo entero") caracter Obligatorio
    file_name VARCHAR(255) NOT NULL, -- Nombre del archivo ("Tipo texto Variable con un limite de 255") caracter Obligatorio
    file_path VARCHAR(500) NOT NULL, -- Ruta del archivo ("Tipo texto Variable con un limite de 500") caracter Obligatorio
    file_type VARCHAR(100) NOT NULL, -- Tipo de archivo (ej: imagen, video) ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    file_size INT, -- Tamaño del archivo en bytes ("tipo entero")
    mime_type VARCHAR(100), -- Tipo MIME del archivo ("Tipo texto Variable con un limite de 100")
    alt_text VARCHAR(255), -- Texto alternativo para accesibilidad ("Tipo texto Variable con un limite de 255")
    is_primary BOOLEAN DEFAULT FALSE, -- Es de "tipo Logico de verdad o falso" el cual tiene un defecto de falso("0"), Indica si es la imagen principal
    display_order INT DEFAULT 0, -- Orden de visualización ("tipo entero") con valor por defecto 0
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el archivo, almacenando automáticamente la fecha y hora actual
    
    FOREIGN KEY (mediable_id) REFERENCES products(id) ON DELETE CASCADE, -- Clave foránea opcional que referencia productos (para consistencia referencial)
    INDEX idx_mediable (mediable_type, mediable_id), -- Índice para búsquedas rápidas por entidad asociada
    INDEX idx_is_primary (is_primary), -- Índice para filtrar archivos principales rápidamente
    INDEX idx_display_order (display_order) -- Índice para ordenar archivos por orden de visualización
) ENGINE=InnoDB;

-- =============================================
-- RELACIONES N A N POLIMÓRFICAS
-- =============================================

-- Tabla para relaciones polimórficas N:N
CREATE TABLE categorizables (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla categorizables
    category_id INT NOT NULL, -- Referencia a la categoría ("tipo entero") caracter Obligatorio
    categorizable_type VARCHAR(50) NOT NULL, -- Tipo de entidad asociada ('product', 'service') ("Tipo texto Variable con un limite de 50") caracter Obligatorio
    categorizable_id INT NOT NULL, -- ID de la entidad asociada ("tipo entero") caracter Obligatorio
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó la relación, almacenando automáticamente la fecha y hora actual
    
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE, -- Clave foránea que referencia la categoría. Si se elimina la categoría, se eliminan automáticamente sus relaciones
    UNIQUE KEY unique_categorizable (category_id, categorizable_type, categorizable_id), -- Restricción única para evitar categorizaciones duplicadas
    INDEX idx_categorizable (categorizable_type, categorizable_id), -- Índice para búsquedas rápidas por entidad asociada
    INDEX idx_category_id (category_id) -- Índice para búsquedas rápidas por categoría
) ENGINE=InnoDB;

-- =============================================
-- TABLAS ADICIONALES PARA COMPLETAR EL SISTEMA
-- =============================================

-- Tabla de clientes (personas naturales)
CREATE TABLE individual_customers (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla individual_customers
    first_name VARCHAR(100) NOT NULL, -- Nombre del cliente ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    last_name VARCHAR(100) NOT NULL, -- Apellido del cliente ("Tipo texto Variable con un limite de 100") caracter Obligatorio
    email VARCHAR(255) UNIQUE NOT NULL, -- Email del cliente ("Tipo texto Variable con un limite de 255") caracter Unico y Obligatorio
    phone VARCHAR(20), -- Teléfono del cliente ("Tipo texto Variable con un limite de 20")
    date_of_birth DATE, -- Fecha de nacimiento del cliente ("tipo Fecha")
    preferences JSON, -- Preferencias de evento en formato JSON ("tipo JSON") para almacenar datos estructurados
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el cliente, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del cliente. Se actualiza automáticamente al modificar el registro
    
    INDEX idx_email (email), -- Índice para búsquedas rápidas por email
    INDEX idx_full_name (first_name, last_name) -- Índice compuesto para búsquedas rápidas por nombre completo
) ENGINE=InnoDB;

-- Tabla de clientes (empresas)
CREATE TABLE business_customers (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla business_customers
    company_name VARCHAR(255) NOT NULL, -- Nombre de la empresa ("Tipo texto Variable con un limite de 255") caracter Obligatorio
    contact_person VARCHAR(255), -- Persona de contacto en la empresa ("Tipo texto Variable con un limite de 255")
    email VARCHAR(255) UNIQUE NOT NULL, -- Email de contacto ("Tipo texto Variable con un limite de 255") caracter Unico y Obligatorio
    phone VARCHAR(20), -- Teléfono de contacto ("Tipo texto Variable con un limite de 20")
    tax_id VARCHAR(50), -- Número de identificación fiscal de la empresa ("Tipo texto Variable con un limite de 50")
    business_type VARCHAR(100), -- Tipo de negocio (ej: Corporativo, Wedding Planner) ("Tipo texto Variable con un limite de 100")
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el cliente empresarial, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del cliente empresarial. Se actualiza automáticamente al modificar el registro
    
    INDEX idx_company_name (company_name), -- Índice para búsquedas rápidas por nombre de empresa
    INDEX idx_email (email) -- Índice para búsquedas rápidas por email
) ENGINE=InnoDB;

-- Tabla unificada de pedidos
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla orders
    order_number VARCHAR(50) UNIQUE NOT NULL, -- Número único del pedido ("Tipo texto Variable con un limite de 50") caracter Unico y Obligatorio
    orderable_type VARCHAR(50) NOT NULL, -- Tipo de cliente ('individual_customer', 'business_customer') ("Tipo texto Variable con un limite de 50") caracter Obligatorio
    orderable_id INT NOT NULL, -- ID del cliente ("tipo entero") caracter Obligatorio
    total_amount DECIMAL(10,2) NOT NULL, -- Monto total del pedido ("Tipo decimal con 10 digitos en total y 2 decimales") caracter Obligatorio
    status ENUM('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending', -- Estado actual del pedido ("Tipo enumerado") con valor por defecto 'pending'
    shipping_address TEXT NOT NULL, -- Dirección de envío ("tipo Texto") caracter Obligatorio
    billing_address TEXT, -- Dirección de facturación ("tipo Texto")
    notes TEXT, -- Notas adicionales del pedido ("tipo Texto")
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el pedido, almacenando automáticamente la fecha y hora actual
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Registra la última modificación del pedido. Se actualiza automáticamente al modificar el registro
    
    INDEX idx_order_number (order_number), -- Índice para búsquedas rápidas por número de pedido
    INDEX idx_orderable (orderable_type, orderable_id), -- Índice para búsquedas rápidas por cliente
    INDEX idx_status (status), -- Índice para filtrar pedidos por estado rápidamente
    INDEX idx_created_at (created_at) -- Índice para filtrar pedidos por fecha de creación
) ENGINE=InnoDB;

-- Tabla de items del pedido
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla order_items
    order_id INT NOT NULL, -- Referencia al pedido ("tipo entero") caracter Obligatorio
    product_id INT NOT NULL, -- Referencia al producto ("tipo entero") caracter Obligatorio
    quantity INT NOT NULL, -- Cantidad del producto en el pedido ("tipo entero") caracter Obligatorio
    unit_price DECIMAL(10,2) NOT NULL, -- Precio unitario en el momento del pedido ("Tipo decimal con 10 digitos en total y 2 decimales") caracter Obligatorio
    total_price DECIMAL(10,2) NOT NULL, -- Precio total (cantidad * precio unitario) ("Tipo decimal con 10 digitos en total y 2 decimales") caracter Obligatorio
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el ítem, almacenando automáticamente la fecha y hora actual
    
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE, -- Clave foránea que referencia al pedido. Si se elimina el pedido, se eliminan automáticamente sus ítems
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT, -- Clave foránea que referencia al producto. No permite eliminar productos con pedidos asociados
    INDEX idx_order_id (order_id), -- Índice para búsquedas rápidas por pedido
    INDEX idx_product_id (product_id) -- Índice para búsquedas rápidas por producto
) ENGINE=InnoDB;

-- Tabla de inventario (historial de movimientos)
CREATE TABLE inventory_logs (
    id INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único de la tabla inventory_logs
    product_id INT NOT NULL, -- Referencia al producto ("tipo entero") caracter Obligatorio
    change_quantity INT NOT NULL, -- Cambio en la cantidad (Positivo para entradas, negativo para salidas) ("tipo entero") caracter Obligatorio
    new_quantity INT NOT NULL, -- Nueva cantidad en inventario después del cambio ("tipo entero") caracter Obligatorio
    reason ENUM('purchase', 'sale', 'adjustment', 'return', 'damage') NOT NULL, -- Motivo del movimiento de inventario ("Tipo enumerado") caracter Obligatorio
    reference_id INT NULL, -- ID de referencia (pedido, orden de compra, etc.) ("tipo entero")
    reference_type VARCHAR(50) NULL, -- Tipo de referencia ('order', 'purchase_order') ("Tipo texto Variable con un limite de 50")
    notes TEXT, -- Notas adicionales sobre el movimiento ("tipo Texto")
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Registra cuando se creó el movimiento, almacenando automáticamente la fecha y hora actual
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE, -- Clave foránea que referencia al producto. Si se elimina el producto, se elimina su historial
    INDEX idx_product_id (product_id), -- Índice para búsquedas rápidas por producto
    INDEX idx_created_at (created_at), -- Índice para filtrar movimientos por fecha
    INDEX idx_reason (reason) -- Índice para filtrar movimientos por motivo
) ENGINE=InnoDB;