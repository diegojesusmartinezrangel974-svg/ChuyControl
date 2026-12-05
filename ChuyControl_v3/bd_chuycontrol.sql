CREATE DATABASE bd_chuycontrol_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE bd_chuycontrol_test;

CREATE TABLE usuarios (
  id_usuario INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  usuario CHAR(50) NOT NULL UNIQUE,
  contrasena_hash VARBINARY(255) NOT NULL,
  rol ENUM('administrador','empleado') NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  nombres CHAR(100) NULL,
  apellidos CHAR(100) NULL,
  telefono CHAR(20) NULL
) ENGINE=InnoDB;

CREATE TABLE privilegios (
  id_privilegio INT AUTO_INCREMENT PRIMARY KEY,
  nombre CHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE usuario_privilegio (
  id_usuario INT NOT NULL,
  id_privilegio INT NOT NULL,
  PRIMARY KEY (id_usuario,id_privilegio),
  FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario),
  FOREIGN KEY (id_privilegio) REFERENCES privilegios (id_privilegio)
) ENGINE=InnoDB;

CREATE TABLE proveedores (
  id_proveedor INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  nombre CHAR(120) NOT NULL,
  telefono CHAR(20) NULL,
  correo CHAR(120) NULL,
  calle CHAR(100) NULL,
  numero CHAR(20) NULL,
  colonia CHAR(100) NULL,
  codigo_postal CHAR(10) NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE productos (
  id_producto INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  nombre CHAR(100) NOT NULL,
  categoria CHAR(60) NOT NULL,
  precio_venta DECIMAL(10,2) NOT NULL,
  stock_minimo INT NOT NULL DEFAULT 0,
  id_usuario_registro INT NOT NULL,
  descripcion TEXT NULL,
  precio_costo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  stock_maximo INT NOT NULL DEFAULT 999999,
  id_proveedor INT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  codigo CHAR(40) NULL UNIQUE,
  id_usuario_modificacion INT NULL,
  fecha_modificacion DATETIME NULL,
  CHECK (stock_minimo >= 0 AND stock_maximo >= stock_minimo),
  CHECK (precio_costo >= 0 AND precio_venta >= 0),
  FOREIGN KEY (id_usuario_registro) REFERENCES usuarios (id_usuario),
  FOREIGN KEY (id_usuario_modificacion) REFERENCES usuarios (id_usuario) ON DELETE SET NULL,
  FOREIGN KEY (id_proveedor) REFERENCES proveedores (id_proveedor) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE movimientos (
  id_movimiento INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_producto INT NOT NULL,
  id_usuario INT NOT NULL,
  tipo ENUM('entrada','salida') NOT NULL,
  cantidad INT NOT NULL,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  motivo TEXT NULL,
  CHECK (cantidad > 0),
  FOREIGN KEY (id_producto) REFERENCES productos (id_producto),
  FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE pedidos (
  id_pedido INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_proveedor INT NOT NULL,
  id_usuario INT NOT NULL,
  fecha_pedido DATE NOT NULL,
  fecha_entrega_estimada DATE NULL,
  fecha_entrega_real DATE NULL,
  estado ENUM('creado','en_proceso','enviado','retrasado','entregado','cancelado') NOT NULL DEFAULT 'creado',
  observaciones TEXT NULL,
  FOREIGN KEY (id_proveedor) REFERENCES proveedores (id_proveedor),
  FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB;

CREATE TABLE detalle_pedido (
  id_detalle_pedido INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_pedido INT NOT NULL,
  id_producto INT NOT NULL,
  cantidad INT NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  UNIQUE (id_pedido,id_producto),
  CHECK (cantidad > 0 AND precio_unitario >= 0),
  FOREIGN KEY (id_producto) REFERENCES productos (id_producto),
  FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE VIEW v_existencias AS SELECT p.id_producto, COALESCE(SUM(CASE m.tipo WHEN 'entrada' THEN m.cantidad WHEN 'salida' THEN -m.cantidad END),0) AS stock FROM productos p LEFT JOIN movimientos m ON m.id_producto=p.id_producto GROUP BY p.id_producto;

CREATE VIEW v_retrasos AS SELECT id_pedido, CASE WHEN fecha_entrega_estimada IS NULL OR estado='cancelado' THEN NULL ELSE GREATEST(0,DATEDIFF(COALESCE(fecha_entrega_real,CURRENT_DATE),fecha_entrega_estimada)) END AS dias_retraso FROM pedidos;