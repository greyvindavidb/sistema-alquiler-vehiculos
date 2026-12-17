/*
Triggers de auditoría para contratos, tarifas y usuarios.
Ejecutar una vez sobre la misma base de datos que contiene las tablas y auditoria.
No modifica el esquema de esas tablas.
*/

CREATE OR ALTER TRIGGER trg_auditoria_contrato
ON contrato
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @usuario INT = TRY_CONVERT(INT, SESSION_CONTEXT(N'usuario'));

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, valor_nuevo, descripcion)
        SELECT N'UPDATE', N'contrato', CAST(i.id_contrato AS NVARCHAR(50)), @usuario,
               (SELECT d.* FROM deleted d WHERE d.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Modificación de contrato'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_nuevo, descripcion)
        SELECT N'INSERT', N'contrato', CAST(i.id_contrato AS NVARCHAR(50)), @usuario,
               (SELECT i2.* FROM inserted i2 WHERE i2.id_contrato = i.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Creación de contrato'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, descripcion)
        SELECT N'DELETE', N'contrato', CAST(d.id_contrato AS NVARCHAR(50)), @usuario,
               (SELECT d2.* FROM deleted d2 WHERE d2.id_contrato = d.id_contrato FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Eliminación de contrato'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_tarifa
ON tarifa
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @usuario INT = TRY_CONVERT(INT, SESSION_CONTEXT(N'usuario'));

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, valor_nuevo, descripcion)
        SELECT N'UPDATE', N'tarifa', CAST(i.id_tarifa AS NVARCHAR(50)), @usuario,
               (SELECT d.* FROM deleted d WHERE d.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.* FROM inserted i2 WHERE i2.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Modificación de tarifa'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_nuevo, descripcion)
        SELECT N'INSERT', N'tarifa', CAST(i.id_tarifa AS NVARCHAR(50)), @usuario,
               (SELECT i2.* FROM inserted i2 WHERE i2.id_tarifa = i.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Creación de tarifa'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, descripcion)
        SELECT N'DELETE', N'tarifa', CAST(d.id_tarifa AS NVARCHAR(50)), @usuario,
               (SELECT d2.* FROM deleted d2 WHERE d2.id_tarifa = d.id_tarifa FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Eliminación de tarifa'
        FROM deleted d;
END;
GO

CREATE OR ALTER TRIGGER trg_auditoria_usuario
ON usuario
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @usuario INT = TRY_CONVERT(INT, SESSION_CONTEXT(N'usuario'));

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, valor_nuevo, descripcion)
        SELECT N'UPDATE', N'usuario', CAST(i.id_usuario AS NVARCHAR(50)), @usuario,
               (SELECT d.id_usuario, d.id_rol, d.nombre_usuario, d.nombre_completo, d.activo, d.fecha_creacion
                FROM deleted d WHERE d.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               (SELECT i2.id_usuario, i2.id_rol, i2.nombre_usuario, i2.nombre_completo, i2.activo, i2.fecha_creacion
                FROM inserted i2 WHERE i2.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Modificación de usuario'
        FROM inserted i;
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_nuevo, descripcion)
        SELECT N'INSERT', N'usuario', CAST(i.id_usuario AS NVARCHAR(50)), @usuario,
               (SELECT i2.id_usuario, i2.id_rol, i2.nombre_usuario, i2.nombre_completo, i2.activo, i2.fecha_creacion
                FROM inserted i2 WHERE i2.id_usuario = i.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Creación de usuario'
        FROM inserted i;
    ELSE
        INSERT INTO auditoria (accion, tabla_afectada, id_registro, id_usuario, valor_anterior, descripcion)
        SELECT N'DELETE', N'usuario', CAST(d.id_usuario AS NVARCHAR(50)), @usuario,
               (SELECT d2.id_usuario, d2.id_rol, d2.nombre_usuario, d2.nombre_completo, d2.activo, d2.fecha_creacion
                FROM deleted d2 WHERE d2.id_usuario = d.id_usuario FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
               N'Eliminación de usuario'
        FROM deleted d;
END;
GO
