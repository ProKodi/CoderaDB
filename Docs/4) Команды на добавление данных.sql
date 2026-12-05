-- PostgreSQL 18. Демонстрационные данные для базы codera.
-- Выполнить один раз в базе codera после блока 2 скрипта создания БД.
-- Например, из корня проекта:
-- psql -h localhost -p 5432 -U postgres -d codera -v ON_ERROR_STOP=1 -f "Docs/4) Команды на добавление данных.sql"
-- Повторное выполнение вызовет конфликт уникальности; транзакция откатится.
--
-- Все имена и адреса вымышлены. Пароль всех тестовых пользователей:
-- CoderaDemo2026! (в password_hash хранится заранее вычисленный bcrypt, cost=10).
-- Формат хеша пароля в ER не задан; приложение должно поддерживать bcrypt
-- либо заменить демонстрационные хеши на формат своего механизма авторизации.
-- Хеши тестовых токенов и кодов вычисляются встроенной функцией SHA-256;
-- установка расширений PostgreSQL не требуется.
-- Статусы active, blocked, pending выбраны для демонстрации.
-- Даты отсчитываются от начала транзакции: будут и действующие, и истёкшие сессии.
-- 10 пользователей, 12 сессий, 3 изменения почты, 6 подтверждений, 2 администратора.

BEGIN;

DO $$
BEGIN
    IF current_database() <> 'codera' THEN
        RAISE EXCEPTION 'Демонстрационные данные нужно добавлять в базу codera.';
    END IF;
END;
$$;

INSERT INTO public.users
    (login, email, name, password_hash, status,
     can_create_courses, two_factor_enabled, created_at)
VALUES
    ('admin', 'admin@example.com', 'Алексей Смирнов',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', true, true, CURRENT_TIMESTAMP - INTERVAL '90 days'),
    ('moderator', 'moderator@example.com', 'Марина Волкова',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', false, true, CURRENT_TIMESTAMP - INTERVAL '85 days'),
    ('anna', 'anna@example.com', 'Анна Кузнецова',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', true, true, CURRENT_TIMESTAMP - INTERVAL '75 days'),
    ('ivan', 'ivan@example.com', 'Иван Петров',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', false, false, CURRENT_TIMESTAMP - INTERVAL '60 days'),
    ('elena', 'elena@example.com', 'Елена Соколова',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', true, true, CURRENT_TIMESTAMP - INTERVAL '55 days'),
    ('dmitry', 'dmitry@example.com', 'Дмитрий Орлов',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', false, false, CURRENT_TIMESTAMP - INTERVAL '40 days'),
    ('maria', 'maria@example.com', 'Мария Васильева',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', false, false, CURRENT_TIMESTAMP - INTERVAL '30 days'),
    ('sergey', 'sergey@example.com', 'Сергей Морозов',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'blocked', false, false, CURRENT_TIMESTAMP - INTERVAL '25 days'),
    ('olga', NULL, 'Ольга Новикова',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'active', false, false, CURRENT_TIMESTAMP - INTERVAL '10 days'),
    ('guest', NULL, 'Павел Лебедев',
     '$2a$10$Q5YQcm.otRp3EmLbWeX.se5sJwzlfa1CTq4r5gPLzrKCkkUA7PPOu',
     'pending', false, false, CURRENT_TIMESTAMP - INTERVAL '1 day');

-- Идентификаторы генерируются базой. Связанные записи находят пользователя
-- по уникальному логину, поэтому конкретные числовые ID не фиксируются.
-- Исходные тестовые токены содержатся в столбце token исходного набора VALUES.
INSERT INTO public.user_sessions (user_id, token_hash, created_at, expires_at)
SELECT u.id,
       encode(sha256(convert_to(s.token, 'UTF8')), 'hex'),
       s.created_at,
       s.expires_at
FROM (VALUES
    ('admin', 'codera-demo-session-admin-desktop',
     CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('admin', 'codera-demo-session-admin-mobile',
     CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP + INTERVAL '6 days'),
    ('moderator', 'codera-demo-session-moderator',
     CURRENT_TIMESTAMP - INTERVAL '4 hours', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('anna', 'codera-demo-session-anna-desktop',
     CURRENT_TIMESTAMP - INTERVAL '3 hours', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('anna', 'codera-demo-session-anna-mobile',
     CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP + INTERVAL '5 days'),
    ('ivan', 'codera-demo-session-ivan-current',
     CURRENT_TIMESTAMP - INTERVAL '1 hour', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('ivan', 'codera-demo-session-ivan-expired',
     CURRENT_TIMESTAMP - INTERVAL '20 days', CURRENT_TIMESTAMP - INTERVAL '13 days'),
    ('elena', 'codera-demo-session-elena',
     CURRENT_TIMESTAMP - INTERVAL '30 minutes', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('dmitry', 'codera-demo-session-dmitry-expired',
     CURRENT_TIMESTAMP - INTERVAL '15 days', CURRENT_TIMESTAMP - INTERVAL '8 days'),
    ('maria', 'codera-demo-session-maria',
     CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP + INTERVAL '7 days'),
    ('sergey', 'codera-demo-session-sergey-expired',
     CURRENT_TIMESTAMP - INTERVAL '10 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
    ('olga', 'codera-demo-session-olga',
     CURRENT_TIMESTAMP - INTERVAL '20 minutes', CURRENT_TIMESTAMP + INTERVAL '7 days')
) AS s(login, token, created_at, expires_at)
JOIN public.users AS u ON u.login = s.login;

-- Примеры смены имеющейся почты и добавления почты пользователю без адреса.
INSERT INTO public.email_change (user_id, target_email, code_hash, created_at)
SELECT u.id,
       e.target_email,
       encode(sha256(convert_to(e.code, 'UTF8')), 'hex'),
       e.created_at
FROM (VALUES
    ('ivan', 'ivan.new@example.com', '184205', CURRENT_TIMESTAMP - INTERVAL '5 minutes'),
    ('elena', 'elena.new@example.com', '629314', CURRENT_TIMESTAMP - INTERVAL '3 minutes'),
    ('olga', 'olga@example.com', '735820', CURRENT_TIMESTAMP - INTERVAL '1 minute')
) AS e(login, target_email, code, created_at)
JOIN public.users AS u ON u.login = e.login;

-- У одного пользователя может быть несколько запросов подтверждения.
INSERT INTO public.action_challenge (user_id, code_hash, created_at)
SELECT u.id,
       encode(sha256(convert_to(c.code, 'UTF8')), 'hex'),
       c.created_at
FROM (VALUES
    ('admin', '903172', CURRENT_TIMESTAMP - INTERVAL '2 minutes'),
    ('anna', '417628', CURRENT_TIMESTAMP - INTERVAL '4 minutes'),
    ('anna', '582103', CURRENT_TIMESTAMP - INTERVAL '1 minute'),
    ('ivan', '268459', CURRENT_TIMESTAMP - INTERVAL '3 minutes'),
    ('maria', '751936', CURRENT_TIMESTAMP - INTERVAL '2 minutes'),
    ('elena', '346087', CURRENT_TIMESTAMP - INTERVAL '1 minute')
) AS c(login, code, created_at)
JOIN public.users AS u ON u.login = c.login;

INSERT INTO public.admins (id_users, admins_email)
SELECT u.id, a.admins_email
FROM (VALUES
    ('admin', 'platform.admin@example.com'),
    ('moderator', 'platform.moderator@example.com')
) AS a(login, admins_email)
JOIN public.users AS u ON u.login = a.login;

COMMIT;

-- Контроль количества записей после заполнения.
SELECT 'users' AS table_name, count(*) AS row_count FROM public.users
UNION ALL
SELECT 'user_sessions', count(*) FROM public.user_sessions
UNION ALL
SELECT 'email_change', count(*) FROM public.email_change
UNION ALL
SELECT 'action_challenge', count(*) FROM public.action_challenge
UNION ALL
SELECT 'admins', count(*) FROM public.admins;
