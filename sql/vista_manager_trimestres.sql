-- Migración: vista de mánager por trabajador, trimestres por persona y alta a nombre de otros
-- - Javi pasa a responsable de equipo (sin objetivo individual).
-- - Trimestres configurables por trabajador (mes de inicio del T1). Por defecto 1 (natural).
-- - El mánager puede registrar ventas a nombre de sus trabajadores.

-- === Mes de inicio de trimestres por persona (1=Ene ... 12=Dic). Por defecto natural (Ene). ===
ALTER TABLE perfiles ADD COLUMN IF NOT EXISTS trimestre_inicio_mes smallint NOT NULL DEFAULT 1
  CHECK (trimestre_inicio_mes BETWEEN 1 AND 12);
UPDATE perfiles SET trimestre_inicio_mes = 1 WHERE trimestre_inicio_mes IS NULL;

-- === RLS: el mánager puede INSERTAR ventas de sus subordinados (altas a su nombre) ===
DROP POLICY IF EXISTS "manager inserta ventas equipo" ON ventas;
CREATE POLICY "manager inserta ventas equipo" ON ventas FOR INSERT
  WITH CHECK (public.es_mi_subordinado(usuario_id));

-- === Javi sin objetivo individual (su KPI es la consecución del equipo) ===
UPDATE perfiles SET meta_valor = 0, meta_puntos = 0
  WHERE id = '60406a79-e604-46de-a935-eef758dd9c97';
