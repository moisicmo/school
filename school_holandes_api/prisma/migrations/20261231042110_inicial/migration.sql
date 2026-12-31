-- CreateEnum
CREATE TYPE "Role" AS ENUM ('PADRE', 'PROFESOR', 'REGENTE', 'ADMINISTRATIVO', 'DIRECCION');

-- CreateEnum
CREATE TYPE "AccountState" AS ENUM ('PENDIENTE_ACTIVACION', 'ACTIVO');

-- CreateEnum
CREATE TYPE "Relationship" AS ENUM ('MADRE', 'PADRE', 'TUTOR', 'ABUELO', 'OTRO');

-- CreateEnum
CREATE TYPE "SessionPlatform" AS ENUM ('ANDROID', 'WEB');

-- CreateEnum
CREATE TYPE "DevicePlatform" AS ENUM ('ANDROID', 'IOS');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "username" VARCHAR(50) NOT NULL,
    "email" VARCHAR(150),
    "full_name" VARCHAR(201) NOT NULL,
    "first_names" VARCHAR(100),
    "last_names" VARCHAR(100),
    "phone" VARCHAR(20),
    "roles" "Role"[],
    "password_hash" TEXT NOT NULL,
    "state" "AccountState" NOT NULL DEFAULT 'PENDIENTE_ACTIVACION',
    "active" BOOLEAN NOT NULL DEFAULT true,
    "last_login" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "guardian_children" (
    "user_id" UUID NOT NULL,
    "student_code" INTEGER NOT NULL,
    "relationship" "Relationship" NOT NULL,

    CONSTRAINT "guardian_children_pkey" PRIMARY KEY ("user_id","student_code")
);

-- CreateTable
CREATE TABLE "sessions" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "platform" "SessionPlatform" NOT NULL,
    "description" VARCHAR(100) NOT NULL,
    "refresh_hash" CHAR(64) NOT NULL,
    "opened_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "used_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "devices" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "session_id" UUID NOT NULL,
    "token" VARCHAR(500) NOT NULL,
    "platform" "DevicePlatform" NOT NULL,
    "description" VARCHAR(100),
    "registered_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "devices_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_username_key" ON "users"("username");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "sessions_refresh_hash_key" ON "sessions"("refresh_hash");

-- CreateIndex
CREATE INDEX "sessions_user_id_idx" ON "sessions"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "devices_token_key" ON "devices"("token");

-- CreateIndex
CREATE INDEX "devices_user_id_idx" ON "devices"("user_id");

-- CreateIndex
CREATE INDEX "devices_session_id_idx" ON "devices"("session_id");

-- AddForeignKey
ALTER TABLE "guardian_children" ADD CONSTRAINT "guardian_children_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devices" ADD CONSTRAINT "devices_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devices" ADD CONSTRAINT "devices_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "sessions"("id") ON DELETE CASCADE ON UPDATE CASCADE;
