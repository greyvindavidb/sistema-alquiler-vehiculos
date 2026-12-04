/*
Triggers de auditoría para contratos, pagos, cargos, depositos, tarifas y usuarios.
Ejecutar una vez sobre la misma base de datos que contiene las tablas y auditoria.
No modifica el esquema de esas tablas.
*/

CREATE OR ALTER TRIGGER trg_auditoria_contrato
ON contrato
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'contrato', CAST(i.id_contrato AS NVARCHAR(50)),
               (SELECT d.* FROM deleted d WHERE d.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de contrato'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'contrato', CAST(i.id_contrato AS NVARCHAR(50)),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de contrato'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'contrato', CAST(d.id_contrato AS NVARCHAR(50)),
               (SELECT d2.* FROM deleted d2 WHERE d2.id_contrato = d.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de contrato'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_pago
ON pago
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'pago', CAST(i.id_pago AS NVARCHAR(50)),
               (SELECT d.* FROM deleted d WHERE d.id_pago = i.id_pago FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_pago = i.id_pago FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de pago'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'pago', CAST(i.id_pago AS NVARCHAR(50)),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_pago = i.id_pago FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de pago'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'pago', CAST(d.id_pago AS NVARCHAR(50)),
               (SELECT d2.* FROM deleted d2 WHERE d2.id_pago = d.id_pago FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de pago'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_cargo
ON cargo
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'cargo', CAST(i.id_cargo AS NVARCHAR(50)),
               (SELECT d.* FROM deleted d WHERE d.id_cargo = i.id_cargo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_cargo = i.id_cargo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de cargo'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'cargo', CAST(i.id_cargo AS NVARCHAR(50)),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_cargo = i.id_cargo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de cargo'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'cargo', CAST(d.id_cargo AS NVARCHAR(50)),
               (SELECT d2.* FROM deleted d2 WHERE d2.id_cargo = d.id_cargo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de cargo'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_deposito
ON deposito
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'deposito', CAST(i.id_deposito AS NVARCHAR(50)),
               (SELECT d.* FROM deleted d WHERE d.id_deposito = i.id_deposito FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_deposito = i.id_deposito FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de depósito'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'deposito', CAST(i.id_deposito AS NVARCHAR(50)),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_deposito = i.id_deposito FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de depósito'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'deposito', CAST(d.id_deposito AS NVARCHAR(50)),
               (SELECT d2.* FROM deleted d2 WHERE d2.id_deposito = d.id_deposito FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de depósito'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_tarifa
ON tarifa
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'tarifa', CAST(i.id_tarifa AS NVARCHAR(50)),
               (SELECT d.* FROM deleted d WHERE d.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de tarifa'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'tarifa', CAST(i.id_tarifa AS NVARCHAR(50)),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de tarifa'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'tarifa', CAST(d.id_tarifa AS NVARCHAR(50)),
               (SELECT d2.* FROM deleted d2 WHERE d2.id_tarifa = d.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de tarifa'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_usuario
ON usuario
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, valor_nuevo, descripcion)
        SELECT 'UPDATE', 'usuario', CAST(i.id_usuario AS NVARCHAR(50)),
               (SELECT d.id_usuario, d.id_rol, d.nombre_usuario, d.nombre_completo, d.activo, d.fecha_creacion
                FROM deleted d WHERE d.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.id_usuario, i2.id_rol, i2.nombre_usuario, i2.nombre_completo, i2.activo, i2.fecha_creacion
                FROM inserted i2 WHERE i2.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Modificación de usuario'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_nuevo, descripcion)
        SELECT 'INSERT', 'usuario', CAST(i.id_usuario AS NVARCHAR(50)),
               (SELECT i2.id_usuario, i2.id_rol, i2.nombre_usuario, i2.nombre_completo, i2.activo, i2.fecha_creacion
                FROM inserted i2 WHERE i2.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Creación de usuario'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, valor_anterior, descripcion)
        SELECT 'DELETE', 'usuario', CAST(d.id_usuario AS NVARCHAR(50)),
               (SELECT d2.id_usuario, d2.id_rol, d2.nombre_usuario, d2.nombre_completo, d2.activo, d2.fecha_creacion
                FROM deleted d2 WHERE d2.id_usuario = d.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               'Eliminación de usuario'
        FROM deleted d;
END;
GO
