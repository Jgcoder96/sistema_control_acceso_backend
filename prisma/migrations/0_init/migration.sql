-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "estado_tarjeta" AS ENUM ('activable', 'activa', 'bloqueada', 'perdida', 'eliminada');

-- CreateEnum
CREATE TYPE "tipo_accion_historial" AS ENUM ('asignacion', 'devolucion', 'bloqueo', 'perdida', 'eliminacion', 'reactivacion');

-- CreateEnum
CREATE TYPE "dia_semana_enum" AS ENUM ('domingo', 'lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado');

-- CreateTable
CREATE TABLE "usuarios" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "nombre" VARCHAR(100) NOT NULL,
    "apellido" VARCHAR(100) NOT NULL,
    "cedula" VARCHAR(20) NOT NULL,
    "correo_electronico" VARCHAR(255) NOT NULL,
    "foto_url" VARCHAR(255),
    "estado" VARCHAR(20) NOT NULL DEFAULT 'activo',
    "clave_hash" VARCHAR(255) NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "usuarios_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "historial_asignaciones" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "tarjeta_id" UUID NOT NULL,
    "usuario_id" UUID NOT NULL,
    "accion" "tipo_accion_historial" NOT NULL,
    "fecha" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "historial_asignaciones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tarjetas" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "codigo" VARCHAR(20) NOT NULL,
    "usuario_id" UUID,
    "estado" "estado_tarjeta" NOT NULL DEFAULT 'activable',
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),
    "asignada_el" TIMESTAMPTZ(6),

    CONSTRAINT "tarjetas_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ubicaciones" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "mesh_id" VARCHAR(17) NOT NULL,
    "nombre" VARCHAR(100) NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "ubicaciones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "puntos_acceso" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "ubicacion_id" UUID NOT NULL,
    "nombre" VARCHAR(100) NOT NULL,
    "mac" VARCHAR(17) NOT NULL,
    "version" INTEGER NOT NULL DEFAULT 1,
    "esta_sincronizado" BOOLEAN NOT NULL DEFAULT false,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "puntos_acceso_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "festivos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "nombre" VARCHAR(100) NOT NULL,
    "dia" INTEGER NOT NULL,
    "mes" INTEGER NOT NULL,
    "anio" INTEGER,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "festivos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "horario_detalles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "horario_id" UUID NOT NULL,
    "dia_semana" "dia_semana_enum",
    "es_festivo" BOOLEAN DEFAULT false,
    "hora_inicio" TIME(6) NOT NULL,
    "hora_fin" TIME(6) NOT NULL,

    CONSTRAINT "horario_detalles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "horarios" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "nombre" VARCHAR(100) NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "horarios_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "permisos_fisicos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "usuario_id" UUID NOT NULL,
    "punto_acceso_id" UUID NOT NULL,
    "horario_id" UUID NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "permisos_fisicos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "app_permisos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" VARCHAR(100) NOT NULL,
    "descripcion" VARCHAR(255),
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "app_permisos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "logs_acceso" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "tarjeta_id" UUID,
    "punto_acceso_id" UUID NOT NULL,
    "codigo_tarjeta" VARCHAR(20) NOT NULL,
    "fecha" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "autorizado" BOOLEAN NOT NULL,

    CONSTRAINT "logs_acceso_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rol_permisos" (
    "rol_id" UUID NOT NULL,
    "permiso_id" UUID NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rol_permisos_pkey" PRIMARY KEY ("rol_id","permiso_id")
);

-- CreateTable
CREATE TABLE "roles" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "nombre" VARCHAR(50) NOT NULL,
    "descripcion" VARCHAR(255),
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "eliminado_el" TIMESTAMPTZ(6),

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "usuario_roles" (
    "usuario_id" UUID NOT NULL,
    "rol_id" UUID NOT NULL,
    "creado_el" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "usuario_roles_pkey" PRIMARY KEY ("usuario_id","rol_id")
);

-- CreateTable
CREATE TABLE "tokens_refresco" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "usuario_id" UUID NOT NULL,
    "token" TEXT NOT NULL,
    "expira_el" TIMESTAMPTZ(6) NOT NULL,
    "creado_el" TIMESTAMPTZ(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "tokens_refresco_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_cedula_key" ON "usuarios"("cedula");

-- CreateIndex
CREATE UNIQUE INDEX "usuarios_correo_electronico_key" ON "usuarios"("correo_electronico");

-- CreateIndex
CREATE UNIQUE INDEX "tarjetas_codigo_key" ON "tarjetas"("codigo");

-- CreateIndex
CREATE UNIQUE INDEX "ubicaciones_mesh_id_key" ON "ubicaciones"("mesh_id");

-- CreateIndex
CREATE UNIQUE INDEX "ubicaciones_nombre_key" ON "ubicaciones"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "puntos_acceso_mac_key" ON "puntos_acceso"("mac");

-- CreateIndex
CREATE UNIQUE INDEX "nombre_unico_por_ubicacion" ON "puntos_acceso"("ubicacion_id", "nombre");

-- CreateIndex
CREATE UNIQUE INDEX "festivos_nombre_key" ON "festivos"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "unique_holiday_date" ON "festivos"("dia", "mes", "anio");

-- CreateIndex
CREATE UNIQUE INDEX "horarios_nombre_key" ON "horarios"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "unique_usuario_punto" ON "permisos_fisicos"("usuario_id", "punto_acceso_id");

-- CreateIndex
CREATE UNIQUE INDEX "app_permisos_slug_key" ON "app_permisos"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "roles_nombre_key" ON "roles"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "tokens_refresco_token_key" ON "tokens_refresco"("token");

-- AddForeignKey
ALTER TABLE "historial_asignaciones" ADD CONSTRAINT "historial_asignaciones_tarjeta_id_fkey" FOREIGN KEY ("tarjeta_id") REFERENCES "tarjetas"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "historial_asignaciones" ADD CONSTRAINT "historial_asignaciones_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tarjetas" ADD CONSTRAINT "tarjetas_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "puntos_acceso" ADD CONSTRAINT "puntos_acceso_ubicacion_id_fkey" FOREIGN KEY ("ubicacion_id") REFERENCES "ubicaciones"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "horario_detalles" ADD CONSTRAINT "horario_detalles_horario_id_fkey" FOREIGN KEY ("horario_id") REFERENCES "horarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "permisos_fisicos" ADD CONSTRAINT "permisos_fisicos_horario_id_fkey" FOREIGN KEY ("horario_id") REFERENCES "horarios"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "permisos_fisicos" ADD CONSTRAINT "permisos_fisicos_punto_acceso_id_fkey" FOREIGN KEY ("punto_acceso_id") REFERENCES "puntos_acceso"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "permisos_fisicos" ADD CONSTRAINT "permisos_fisicos_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "logs_acceso" ADD CONSTRAINT "logs_acceso_punto_acceso_id_fkey" FOREIGN KEY ("punto_acceso_id") REFERENCES "puntos_acceso"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "logs_acceso" ADD CONSTRAINT "logs_acceso_tarjeta_id_fkey" FOREIGN KEY ("tarjeta_id") REFERENCES "tarjetas"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "fk_permiso" FOREIGN KEY ("permiso_id") REFERENCES "app_permisos"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rol_permisos" ADD CONSTRAINT "fk_rol_permiso" FOREIGN KEY ("rol_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usuario_roles" ADD CONSTRAINT "fk_rol" FOREIGN KEY ("rol_id") REFERENCES "roles"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "usuario_roles" ADD CONSTRAINT "fk_usuario" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "tokens_refresco" ADD CONSTRAINT "tokens_refresco_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
