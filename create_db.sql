-- PostgreSQL 18. Источник: Docs/2) ER диаграмма.drawio.
-- В диаграмме фактически 5 таблиц, 24 поля и 4 внешних ключа.
-- Скрипт psql автоматически выполняется образом postgres при первом запуске
-- контейнера с пустым томом данных через /docker-entrypoint-initdb.d.
-- Для ручного запуска из корня проекта:
-- psql -h localhost -p 5432 -U postgres -d postgres -f "Docs/3) Команды на создание БД.sql"
-- Весь файл выполняется через psql: он содержит команды \gexec и \connect.
-- Скрипт предназначен для первоначального создания схемы, а не для миграций.

\set ON_ERROR_STOP on
\encoding UTF8

-- При POSTGRES_DB=codera образ postgres уже создаёт эту базу самостоятельно.
-- CREATE DATABASE выполняется вне транзакции и только при отсутствии базы.
SELECT 'CREATE DATABASE codera WITH TEMPLATE = template0 ENCODING = ''UTF8'''
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'codera')
\gexec

\connect codera

BEGIN;

DO $$
BEGIN
    IF current_database() <> 'codera' THEN
        RAISE EXCEPTION 'Схема должна создаваться в базе codera.';
    END IF;
END;
$$;

-- Технические решения для деталей, не заданных в ER-диаграмме:
-- bigint PK генерируются автоматически, varchar сохраняются без ограничения
-- длины, даты создания получают текущее время, флаги по умолчанию выключены.
-- Допустимые значения status диаграммой не определены, поэтому CHECK для
-- перечисления статусов не вводится. Зависимые записи удаляются с пользователем.

CREATE TABLE public.users (
    id                 bigint GENERATED ALWAYS AS IDENTITY,
    login              varchar NOT NULL,
    email              varchar,
    name               varchar NOT NULL,
    password_hash      text NOT NULL,
    status             varchar NOT NULL,
    can_create_courses boolean NOT NULL DEFAULT false,
    two_factor_enabled boolean NOT NULL DEFAULT false,
    created_at         timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_users PRIMARY KEY (id)
);

-- Регистронезависимая уникальность логина и почты указана в легенде ER.
-- Несколько пользователей могут не иметь почты (email IS NULL).
CREATE UNIQUE INDEX uq_users_login_lower ON public.users (lower(login));
CREATE UNIQUE INDEX uq_users_email_lower ON public.users (lower(email));

CREATE TABLE public.user_sessions (
    id         bigint GENERATED ALWAYS AS IDENTITY,
    user_id    bigint NOT NULL,
    token_hash text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at timestamptz NOT NULL,

    CONSTRAINT pk_user_sessions PRIMARY KEY (id),
    CONSTRAINT uq_user_sessions_token_hash UNIQUE (token_hash),
    CONSTRAINT fk_user_sessions_user FOREIGN KEY (user_id)
        REFERENCES public.users (id) ON DELETE CASCADE,
    CONSTRAINT ck_user_sessions_expiration CHECK (expires_at > created_at)
);

CREATE INDEX ix_user_sessions_user_id ON public.user_sessions (user_id);

-- PK одновременно является FK: у пользователя не более одного
-- текущего запроса на изменение почты.
-- Несмотря на расположение ребра на рисунке, ссылка ведёт на users.id.
CREATE TABLE public.email_change (
    user_id      bigint NOT NULL,
    target_email varchar NOT NULL,
    code_hash    text NOT NULL,
    created_at   timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_email_change PRIMARY KEY (user_id),
    CONSTRAINT fk_email_change_user FOREIGN KEY (user_id)
        REFERENCES public.users (id) ON DELETE CASCADE
);

CREATE TABLE public.action_challenge (
    id         bigint GENERATED ALWAYS AS IDENTITY,
    user_id    bigint NOT NULL,
    code_hash  text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_action_challenge PRIMARY KEY (id),
    CONSTRAINT fk_action_challenge_user FOREIGN KEY (user_id)
        REFERENCES public.users (id) ON DELETE CASCADE
);

CREATE INDEX ix_action_challenge_user_id ON public.action_challenge (user_id);

-- Имена id_users и admins_email сохранены в точности по диаграмме.
-- Наличие записи означает, что пользователь является администратором.
CREATE TABLE public.admins (
    id_users     bigint NOT NULL,
    admins_email varchar NOT NULL,

    CONSTRAINT pk_admins PRIMARY KEY (id_users),
    CONSTRAINT fk_admins_user FOREIGN KEY (id_users)
        REFERENCES public.users (id) ON DELETE CASCADE
);

COMMENT ON TABLE public.users IS 'Пользователи платформы Codera';
COMMENT ON TABLE public.user_sessions IS 'Авторизованные сессии пользователей';
COMMENT ON TABLE public.email_change IS 'Текущие запросы на изменение почты';
COMMENT ON TABLE public.action_challenge IS 'Запросы подтверждения действий';
COMMENT ON TABLE public.admins IS 'Администраторы платформы';

COMMIT;
