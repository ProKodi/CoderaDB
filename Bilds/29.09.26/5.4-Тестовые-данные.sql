-- Codera. Тестовые данные для PostgreSQL 15+.
-- Выполнить после 5.3-Создание-БД.sql в пустых таблицах этой модели.
-- Пример запуска из этой папки
--   psql -X -v ON_ERROR_STOP=1 -d codera -f "5.4-Тестовые-данные.sql"
-- Повторный запуск на заполненных таблицах завершается ошибкой до вставки строк.
-- Вся загрузка выполняется одной транзакцией с блокировкой таблиц.
-- Фиксированные даты описывают учебные события ноября 2026 года, UTC.
-- Доступность сессий/приглашений зависит от текущего времени при просмотре.
-- Пароль всех тестовых аккаунтов — CoderaTest!2026.
-- Формат password_hash — PBKDF2-HMAC-SHA256, 600000 итераций,
-- pbkdf2_sha256$iterations$salt$base64. Подключение этого формата к входу
-- определяется реализацией аутентификации приложения.
-- Хеши сессий, кодов и приглашений — SHA-256 от демонстрационных значений.
-- file_assets содержит демонстрационные метаданные файлов.
-- Объекты хранилища, образы runtime и исполняющий сервис подготавливаются отдельно.
-- Конфигурации окружений и коды verdict иллюстрируют открытые соглашения модели.

BEGIN;
SET LOCAL search_path = public, pg_catalog;
SET LOCAL TIME ZONE 'UTC';

LOCK TABLE
    locales,
    users,
    user_sessions,
    account_challenges,
    file_assets,
    audit_events,
    courses,
    course_memberships,
    course_invitations,
    invitation_acceptances,
    tags,
    course_tags,
    materials,
    material_revisions,
    material_localizations,
    material_files,
    assignments,
    assignment_revisions,
    assignment_localizations,
    assignment_files,
    submissions,
    submission_files,
    assessments,
    assignment_results,
    programming_languages,
    runtime_environments,
    assignment_runtimes,
    test_cases,
    code_submissions,
    code_runs,
    test_results,
    course_messages,
    message_revisions,
    message_localizations,
    polls,
    poll_options,
    poll_option_localizations,
    poll_votes,
    course_suggestions,
    suggestion_votes
IN EXCLUSIVE MODE;

DO $empty_database$
DECLARE
    table_name text;
    has_rows boolean;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        E'locales',
        E'users',
        E'user_sessions',
        E'account_challenges',
        E'file_assets',
        E'audit_events',
        E'courses',
        E'course_memberships',
        E'course_invitations',
        E'invitation_acceptances',
        E'tags',
        E'course_tags',
        E'materials',
        E'material_revisions',
        E'material_localizations',
        E'material_files',
        E'assignments',
        E'assignment_revisions',
        E'assignment_localizations',
        E'assignment_files',
        E'submissions',
        E'submission_files',
        E'assessments',
        E'assignment_results',
        E'programming_languages',
        E'runtime_environments',
        E'assignment_runtimes',
        E'test_cases',
        E'code_submissions',
        E'code_runs',
        E'test_results',
        E'course_messages',
        E'message_revisions',
        E'message_localizations',
        E'polls',
        E'poll_options',
        E'poll_option_localizations',
        E'poll_votes',
        E'course_suggestions',
        E'suggestion_votes'
    ]
    LOOP
        EXECUTE format('SELECT EXISTS (SELECT 1 FROM public.%I)', table_name)
            INTO has_rows;
        IF has_rows THEN
            RAISE EXCEPTION 'Table public.% already contains data', table_name;
        END IF;
    END LOOP;
END;
$empty_database$;

-- Языки содержимого
INSERT INTO locales (code, name)
VALUES
    (E'ru', E'Русский'),
    (E'en', E'English');

-- Пользователи
INSERT INTO users (id, login, email, display_name, password_hash, status, is_system_admin, can_create_courses, two_factor_enabled, preferred_locale, avatar_file_id, created_at)
VALUES
    (1, E'admin', E'admin@example.test', E'Администратор платформы', E'pbkdf2_sha256$600000$codera-demo-user-1$M0Gj8XpchvHVp9QNumZUIBLO6cPclp71rnesXs766rk=', E'active', TRUE, TRUE, TRUE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (2, E'owner', E'owner@example.test', E'Алексей Николаев', E'pbkdf2_sha256$600000$codera-demo-user-2$h/b2cwjAmPksJ9x/gMnvWgj62wFqUMroPISU04MwoEI=', E'active', FALSE, TRUE, TRUE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (3, E'teacher', E'teacher@example.test', E'Елена Иванова', E'pbkdf2_sha256$600000$codera-demo-user-3$l2MaWekLwZfFF1FDDOt8Fg/SVD16EUyiwKMb4gTwVTo=', E'active', FALSE, TRUE, FALSE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (4, E'editor', E'editor@example.test', E'Павел Сидоров', E'pbkdf2_sha256$600000$codera-demo-user-4$g7/JGJgVx/o2cZQW9KZEkNvXxaNkJKMY3BtwWczojN4=', E'active', FALSE, FALSE, FALSE, E'en', NULL, E'2026-11-01 08:00:00+00'),
    (5, E'anna', E'anna@example.test', E'Анна Петрова', E'pbkdf2_sha256$600000$codera-demo-user-5$8nsUM7l0QmG3GLzVAuXtYbZFyp4CSxHqJZHflCIUQP4=', E'active', FALSE, FALSE, FALSE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (6, E'ivan', E'ivan@example.test', E'Иван Васильев', E'pbkdf2_sha256$600000$codera-demo-user-6$B3WioH7uD7p4c6gQYePRw+47WjYwcS0mp8xI6DRQJco=', E'active', FALSE, FALSE, FALSE, E'en', NULL, E'2026-11-01 08:00:00+00'),
    (7, E'maria', E'maria@example.test', E'Мария Алексеева', E'pbkdf2_sha256$600000$codera-demo-user-7$XKUJMoEaRWOxxMwOIPoIPmGiMoSJGRySyL95jqdxNYc=', E'active', FALSE, FALSE, FALSE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (8, E'pending_user', E'pending@example.test', E'Новый пользователь', E'pbkdf2_sha256$600000$codera-demo-user-8$b9BCZVXvJl4BQn2OLEHtAOje8CZhfF+OerS1NuPKEH0=', E'pending', FALSE, FALSE, FALSE, E'ru', NULL, E'2026-11-15 09:00:00+00'),
    (9, E'disabled_user', E'disabled@example.test', E'Отключённый пользователь', E'pbkdf2_sha256$600000$codera-demo-user-9$7y22HyFv8VbLkpcSWsmRWAqoPLABVjuL80T3t1F9MqE=', E'disabled', FALSE, FALSE, FALSE, E'ru', NULL, E'2026-11-01 08:00:00+00'),
    (10, E'deleted_user', E'deleted@example.test', E'Удалённый пользователь', E'pbkdf2_sha256$600000$codera-demo-user-10$pxhaN8b/N+kIrH05l2DJ8nhsJ9oe8y4p9Np6/Kb1VlA=', E'deleted', FALSE, FALSE, FALSE, E'ru', NULL, E'2026-11-01 08:00:00+00');

-- Файлы
INSERT INTO file_assets (id, uploaded_by, storage_key, original_name, mime_type, byte_size, checksum, created_at)
VALUES
    (1, 2, E'demo/avatars/owner.png', E'avatar.png', E'image/png', 2048, E'e1844b277b548b8d0fad30ca1b059f1588354dca58501a3f6881765690eac961', E'2026-11-01 09:00:00+00'),
    (2, 4, E'demo/materials/python-guide.pdf', E'Основы Python.pdf', E'application/pdf', 16384, E'b7e1c954422c3f5b23dc4af376880c4380f7c2a52befcbf6fb3101bd18a94a6f', E'2026-11-02 09:00:00+00'),
    (3, 4, E'demo/assignments/input.csv', E'input.csv', E'text/csv', 1024, E'0a16af6ef996b5ade8ed6121782fcb20ec408cc503dafedcd4927dfadfc25a19', E'2026-11-02 09:00:00+00'),
    (4, 5, E'demo/submissions/report.csv', E'report.csv', E'text/csv', 1536, E'6030d77c475d6a32d97c2e1a4e86d1cf9791718f8a006ad0d5de4332a13cb089', E'2026-11-06 10:00:00+00'),
    (5, 7, E'demo/submissions/explanation.md', E'explanation.md', E'text/markdown', 512, E'0cd66bb487bed3833125d4514af70277140422b2f1d6ce7ff6a290701ed162ea', E'2026-11-07 10:00:00+00'),
    (6, NULL, E'demo/traces/run-2.json', E'run-2.json', E'application/json', 4096, E'a02ab51f8b0bce7ee48e308c70b089d170fadf7d9e3d2523c4248ebb24f19529', E'2026-11-07 10:12:00+00'),
    (7, 3, E'demo/assignments/schema.sql', E'schema.sql', E'application/sql', 768, E'54d15e854aaff4c8d1cf7070ec4d3337c6e61809206fd73015da2fdfcf20d1fc', E'2026-11-03 09:00:00+00');

-- Аватар назначается после вставки метаданных файла из-за взаимных FK.
UPDATE users SET avatar_file_id = 1 WHERE id = 2;

-- Сессии
INSERT INTO user_sessions (id, user_id, token_hash, created_at, expires_at, revoked_at)
VALUES
    (1, 2, E'd29e43fff0fcafa1a844cb54f3131194e816550bd8203f0c27b70d620f987da0', E'2026-11-15 10:00:00+00', E'2026-12-15 10:00:00+00', NULL),
    (2, 5, E'fbe0089e9382b902e73c623ba8129f95fa58224f6f14a297769e58059e19e32b', E'2026-11-03 10:00:00+00', E'2026-12-03 10:00:00+00', E'2026-11-04 11:00:00+00'),
    (3, 6, E'608cef2068e5037733b3193c261290d4074395fd3a9077d2ebb9f46a8c6f7d30', E'2026-11-02 10:00:00+00', E'2026-11-03 10:00:00+00', NULL);

-- Одноразовые подтверждения
INSERT INTO account_challenges (id, user_id, purpose, target_email, code_hash, created_at, expires_at, consumed_at, revoked_at, failed_attempts)
VALUES
    (1, 8, E'registration', E'pending@example.test', E'f34d220eb9ac470540058e3eee27fc7b69633d69a21d01f07538f575b4c5985e', E'2026-11-15 09:00:00+00', E'2026-11-16 09:00:00+00', NULL, NULL, 1),
    (2, 2, E'login_2fa', NULL, E'1ebb46d2cf1508bb59a4eaa39f8f656c3cf33a4917afdc678255f1ce14d66c42', E'2026-11-15 09:55:00+00', E'2026-11-15 10:05:00+00', E'2026-11-15 09:56:00+00', NULL, 0),
    (3, 5, E'password_reset', NULL, E'087c0fcab685347de305729be2fe264bbd0810fb31254f12688f3c0ca993d560', E'2026-11-04 10:55:00+00', E'2026-11-04 11:10:00+00', E'2026-11-04 11:00:00+00', NULL, 0),
    (4, 6, E'email_change', E'ivan.new@example.test', E'643a49488e725ff43548540d31279abb1e9455a60db2db4bac7c4c100ad8a2b8', E'2026-11-14 10:00:00+00', E'2026-11-15 10:00:00+00', NULL, E'2026-11-14 10:05:00+00', 2);

-- Курсы
INSERT INTO courses (id, created_by, title, description, visibility, status, created_at, published_at, deleted_at)
VALUES
    (1, 2, E'Основы программирования на Python', E'Переменные, условия, циклы и первые программы.', E'public', E'published', E'2026-11-02 08:00:00+00', E'2026-11-03 08:00:00+00', NULL),
    (2, 3, E'Реляционные базы данных', E'Таблицы, связи, SQL и ограничения целостности.', E'private', E'published', E'2026-11-02 08:30:00+00', E'2026-11-04 08:00:00+00', NULL),
    (3, 2, E'Алгоритмы', E'Черновик следующего курса.', E'private', E'draft', E'2026-11-03 08:00:00+00', NULL, NULL),
    (4, 2, E'Вводный курс — архив', E'Завершённый поток.', E'public', E'archived', E'2026-11-02 09:00:00+00', E'2026-11-03 09:00:00+00', NULL),
    (5, 2, E'Удалённый учебный курс', E'Пример сохранения истории.', E'private', E'deleted', E'2026-11-02 10:00:00+00', NULL, E'2026-11-10 10:00:00+00');

-- Участники курса
INSERT INTO course_memberships (id, course_id, user_id, role_code, joined_at, left_at)
VALUES
    (1, 1, 2, E'owner', E'2026-11-02 08:00:00+00', NULL),
    (2, 1, 3, E'teacher', E'2026-11-02 08:10:00+00', NULL),
    (3, 1, 4, E'editor', E'2026-11-02 08:20:00+00', NULL),
    (4, 1, 5, E'student', E'2026-11-04 09:00:00+00', NULL),
    (5, 1, 6, E'student', E'2026-11-04 09:10:00+00', NULL),
    (6, 1, 7, E'student', E'2026-11-04 09:20:00+00', NULL),
    (7, 1, 1, E'course_admin', E'2026-11-02 08:30:00+00', NULL),
    (8, 2, 3, E'owner', E'2026-11-02 08:30:00+00', NULL),
    (9, 2, 5, E'student', E'2026-11-04 10:00:00+00', NULL),
    (10, 2, 6, E'student', E'2026-11-04 10:10:00+00', E'2026-11-12 10:00:00+00'),
    (11, 3, 2, E'owner', E'2026-11-03 08:00:00+00', NULL),
    (12, 4, 2, E'owner', E'2026-11-02 09:00:00+00', NULL),
    (13, 5, 2, E'owner', E'2026-11-02 10:00:00+00', E'2026-11-10 10:00:00+00'),
    (14, 1, 9, E'student', E'2026-11-04 09:30:00+00', E'2026-11-11 10:00:00+00');

-- Приглашения
INSERT INTO course_invitations (id, course_id, created_by, token_hash, created_at, expires_at, revoked_at, max_uses)
VALUES
    (1, 1, 2, E'5fb21a55972c9149789400e0f08f84163b0089abf65696e5b9c4c5c324544c7e', E'2026-11-03 09:00:00+00', E'2026-12-03 09:00:00+00', NULL, 10),
    (2, 2, 3, E'7c434a4b7d54bb050362190ffa16448553a4cd4d637ff36058b4a74ada4f4de1', E'2026-11-03 10:00:00+00', E'2026-12-03 10:00:00+00', NULL, NULL),
    (3, 1, 2, E'cb4d5e798e5de33f93e1d768e91903bdd7af78ba32ebb113a2d2563dc7fdf485', E'2026-11-03 11:00:00+00', E'2026-12-03 11:00:00+00', E'2026-11-04 08:00:00+00', 1),
    (4, 2, 3, E'04e49e5902d66a8a27228a6b11ee7f3177853922176bcad184c329bf4df64c58', E'2026-11-03 12:00:00+00', E'2026-11-04 08:00:00+00', NULL, 1);

-- Принятие приглашений
INSERT INTO invitation_acceptances (invitation_id, member_id, accepted_at)
VALUES
    (1, 4, E'2026-11-04 09:00:00+00'),
    (1, 5, E'2026-11-04 09:10:00+00'),
    (1, 6, E'2026-11-04 09:20:00+00'),
    (2, 9, E'2026-11-04 10:00:00+00'),
    (2, 10, E'2026-11-04 10:10:00+00');

-- Теги курсов
INSERT INTO tags (id, name)
VALUES
    (1, E'Python'),
    (2, E'SQL'),
    (3, E'Для начинающих'),
    (4, E'Алгоритмы');

-- Теги конкретного курса
INSERT INTO course_tags (course_id, tag_id)
VALUES
    (1, 1),
    (1, 3),
    (2, 2),
    (2, 3),
    (3, 4),
    (4, 3);

-- Учебные материалы
INSERT INTO materials (id, course_id, created_by, original_locale, position, created_at, deleted_at)
VALUES
    (1, 1, 4, E'ru', 1, E'2026-11-02 09:00:00+00', NULL),
    (2, 2, 3, E'ru', 1, E'2026-11-03 09:00:00+00', NULL),
    (3, 1, 4, E'en', 2, E'2026-11-03 10:00:00+00', E'2026-11-10 10:00:00+00');

-- Ревизии материалов
INSERT INTO material_revisions (id, material_id, revision_no, status, ai_instructions, created_by, created_at, published_at)
VALUES
    (1, 1, 1, E'published', E'Объясняй на простых примерах и предлагай ученику следующий шаг.', 4, E'2026-11-02 09:00:00+00', E'2026-11-03 08:00:00+00'),
    (2, 1, 2, E'draft', E'Добавь примеры работы с целыми числами.', 4, E'2026-11-10 09:00:00+00', NULL),
    (3, 2, 1, E'published', NULL, 3, E'2026-11-03 09:00:00+00', E'2026-11-04 08:00:00+00'),
    (4, 3, 1, E'published', NULL, 4, E'2026-11-03 10:00:00+00', E'2026-11-03 11:00:00+00');

-- Языковые версии материала
INSERT INTO material_localizations (revision_id, locale_code, title, body)
VALUES
    (1, E'ru', E'Переменные и ввод данных', E'Переменная хранит значение. Функция input() читает строку, int() преобразует её в целое число.'),
    (1, E'en', E'Variables and input', E'A variable stores a value. input() reads a string and int() converts it to an integer.'),
    (2, E'ru', E'Переменные и целые числа', E'Черновик новой редакции с примерами арифметики.'),
    (3, E'ru', E'Первичные и внешние ключи', E'Первичный ключ идентифицирует строку. Внешний ключ связывает таблицы.'),
    (3, E'en', E'Primary and foreign keys', E'A primary key identifies a row. A foreign key links tables.'),
    (4, E'en', E'Legacy introduction', E'Archived introduction retained in the history.');

-- Вложения материала
INSERT INTO material_files (revision_id, locale_code, file_id, position)
VALUES
    (1, E'ru', 2, 1),
    (3, E'ru', 7, 1);

-- Учебные работы
INSERT INTO assignments (id, course_id, created_by, original_locale, position, created_at, deleted_at)
VALUES
    (1, 1, 4, E'ru', 1, E'2026-11-03 09:00:00+00', NULL),
    (2, 1, 4, E'ru', 2, E'2026-11-03 09:10:00+00', NULL),
    (3, 1, 4, E'ru', 3, E'2026-11-03 09:20:00+00', NULL),
    (4, 1, 4, E'ru', 4, E'2026-11-03 09:30:00+00', NULL),
    (5, 2, 3, E'ru', 1, E'2026-11-03 10:00:00+00', NULL);

-- Ревизии учебных работ
INSERT INTO assignment_revisions (id, assignment_id, revision_no, status, kind, max_score, deadline_at, created_by, created_at, published_at)
VALUES
    (1, 1, 1, E'published', E'text', 10, E'2026-11-20 20:00:00+00', 4, E'2026-11-03 09:00:00+00', E'2026-11-04 08:00:00+00'),
    (2, 2, 1, E'published', E'file', 20, E'2026-11-21 20:00:00+00', 4, E'2026-11-03 09:10:00+00', E'2026-11-04 08:00:00+00'),
    (3, 3, 1, E'published', E'code', 100, E'2026-11-22 20:00:00+00', 4, E'2026-11-03 09:20:00+00', E'2026-11-04 08:00:00+00'),
    (4, 3, 2, E'draft', E'code', 100, NULL, 4, E'2026-11-10 09:20:00+00', NULL),
    (5, 4, 1, E'published', E'mixed', 50, NULL, 4, E'2026-11-03 09:30:00+00', E'2026-11-04 08:00:00+00'),
    (6, 5, 1, E'published', E'text', 10, E'2026-11-23 20:00:00+00', 3, E'2026-11-03 10:00:00+00', E'2026-11-04 08:00:00+00'),
    (7, 1, 2, E'draft', E'text', 15, NULL, 4, E'2026-11-11 09:00:00+00', NULL);

-- Языковые версии учебной работы
INSERT INTO assignment_localizations (revision_id, locale_code, title, description)
VALUES
    (1, E'ru', E'Что такое переменная?', E'Объясните своими словами назначение переменных.'),
    (1, E'en', E'What is a variable?', E'Explain the purpose of variables in your own words.'),
    (2, E'ru', E'Отчёт в CSV', E'Заполните файл с результатами вычислений и прикрепите его к ответу.'),
    (3, E'ru', E'Сумма двух чисел', E'Прочитайте два целых числа из stdin и выведите их сумму.'),
    (3, E'en', E'Sum of two numbers', E'Read two integers from stdin and print their sum.'),
    (4, E'ru', E'Сумма двух чисел — новая редакция', E'Черновик уточнённого условия.'),
    (5, E'ru', E'Удвоение числа с объяснением', E'Реализуйте solve(n), возвращающую n * 2, добавьте объяснение и файл.'),
    (6, E'ru', E'Назначение внешнего ключа', E'Объясните роль внешнего ключа и приведите пример.'),
    (6, E'en', E'Purpose of a foreign key', E'Explain foreign keys and give an example.'),
    (7, E'ru', E'Переменные и типы', E'Черновик следующей редакции текстовой работы.');

-- Вложения учебной работы
INSERT INTO assignment_files (revision_id, locale_code, file_id, position)
VALUES
    (2, E'ru', 3, 1),
    (6, E'ru', 7, 1);

-- Языки программирования
INSERT INTO programming_languages (id, code, name, is_enabled)
VALUES
    (1, E'python', E'Python', TRUE),
    (2, E'javascript', E'JavaScript', TRUE),
    (3, E'cpp', E'C++', FALSE);

-- Версии окружений выполнения
INSERT INTO runtime_environments (id, language_id, name, runtime_version, image_digest, configuration)
VALUES
    (1, 1, E'Python — учебное окружение', E'3.12', E'demo/python@sha256:1111111111111111111111111111111111111111111111111111111111111111', E'{"entrypoint":"main.py","command":["python","main.py"],"network":false}'),
    (2, 2, E'Node.js — учебное окружение', E'22', E'demo/node@sha256:2222222222222222222222222222222222222222222222222222222222222222', E'{"entrypoint":"main.js","command":["node","main.js"],"network":false}'),
    (3, 3, E'C++ — выключенный язык', E'GCC 14', E'demo/gcc@sha256:3333333333333333333333333333333333333333333333333333333333333333', E'{"entrypoint":"main.cpp","network":false}');

-- Разрешённые окружения работы
INSERT INTO assignment_runtimes (id, assignment_revision_id, environment_id, time_limit_ms, memory_limit_mb)
VALUES
    (1, 3, 1, 1000, 128),
    (2, 3, 2, 2000, 256),
    (3, 5, 1, 1000, 128),
    (4, 4, 1, 1500, 128);

-- Тесты окружения задания
INSERT INTO test_cases (id, assignment_runtime_id, position, kind, input_data, expected_output, checker_code, is_hidden, weight)
VALUES
    (1, 1, 1, E'stdin_stdout', E'2 3\n', E'5\n', NULL, FALSE, 1),
    (2, 1, 2, E'stdin_stdout', E'-5 2\n', E'-3\n', NULL, TRUE, 1),
    (3, 1, 3, E'stdin_stdout', E'0 0\n', E'0\n', NULL, TRUE, 1),
    (4, 2, 1, E'stdin_stdout', E'2 3\n', E'5\n', NULL, FALSE, 1),
    (5, 3, 1, E'stdin_stdout', E'4\n', E'8\n', NULL, FALSE, 1),
    (6, 3, 2, E'unit', NULL, NULL, E'from main import solve\nassert solve(-3) == -6\nassert solve(0) == 0\n', TRUE, 2),
    (7, 4, 1, E'stdin_stdout', E'10 20\n', E'30\n', NULL, FALSE, 1);

-- Попытки сдачи
INSERT INTO submissions (id, assignment_revision_id, member_id, attempt_no, viewed_locale, answer_body, status, submitted_at)
VALUES
    (1, 1, 4, 1, E'ru', E'Переменная связывает имя со значением, которое программа использует в вычислениях.', E'submitted', E'2026-11-05 10:00:00+00'),
    (2, 1, 5, 1, E'en', E'A variable stores a value.', E'withdrawn', E'2026-11-05 11:00:00+00'),
    (3, 2, 4, 1, E'ru', NULL, E'submitted', E'2026-11-06 10:00:00+00'),
    (4, 3, 4, 1, E'ru', NULL, E'submitted', E'2026-11-07 10:00:00+00'),
    (5, 3, 4, 2, E'en', NULL, E'submitted', E'2026-11-07 10:10:00+00'),
    (6, 3, 5, 1, E'en', NULL, E'submitted', E'2026-11-15 10:00:00+00'),
    (7, 5, 6, 1, E'ru', E'Умножаю число на два. Функция solve используется и в программе, и в тесте.', E'submitted', E'2026-11-07 10:05:00+00'),
    (8, 6, 9, 1, E'ru', E'Внешний ключ гарантирует существование связанной записи, например курса участника.', E'submitted', E'2026-11-08 10:00:00+00'),
    (9, 3, 6, 1, E'ru', NULL, E'submitted', E'2026-11-08 11:00:00+00'),
    (10, 3, 5, 2, E'en', NULL, E'submitted', E'2026-11-15 10:05:00+00');

-- Файлы ответа
INSERT INTO submission_files (submission_id, file_id)
VALUES
    (3, 4),
    (7, 5);

-- Код отправленной попытки
INSERT INTO code_submissions (submission_id, assignment_runtime_id, source_code, entrypoint)
VALUES
    (4, 1, E'a, b = map(int, input().split())\nprint(abs(a) + abs(b))\n', E'main.py'),
    (5, 1, E'a, b = map(int, input().split())\nprint(a + b)\n', E'main.py'),
    (6, 2, E'const fs = require(''node:fs'');\nconst [a, b] = fs.readFileSync(0, ''utf8'').trim().split(/\\s+/).map(Number);\nconsole.log(a + b);\n', E'main.js'),
    (7, 3, E'def solve(n):\n    return n * 2\n\nif __name__ == "__main__":\n    print(solve(int(input())))\n', E'main.py'),
    (9, 1, E'a, b = map(int, input().split())\nprint(a + b\n', E'main.py'),
    (10, 1, E'a, b = map(int, input().split())\nprint(a + b)\n', E'main.py');

-- Запуски кода
INSERT INTO code_runs (id, submission_id, status, verdict, compile_output, started_at, finished_at, trace_file_id)
VALUES
    (1, 4, E'finished', E'wrong_answer', NULL, E'2026-11-07 10:00:01+00', E'2026-11-07 10:00:02+00', NULL),
    (2, 5, E'finished', E'accepted', NULL, E'2026-11-07 10:10:01+00', E'2026-11-07 10:10:02+00', 6),
    (3, 6, E'queued', NULL, NULL, NULL, NULL, NULL),
    (4, 7, E'finished', E'accepted', NULL, E'2026-11-07 10:05:01+00', E'2026-11-07 10:05:02+00', NULL),
    (5, 9, E'finished', E'compilation_error', E'SyntaxError: missing closing parenthesis', E'2026-11-08 11:00:01+00', E'2026-11-08 11:00:02+00', NULL),
    (6, 10, E'running', NULL, NULL, E'2026-11-15 10:05:01+00', NULL, NULL),
    (7, 5, E'failed', E'internal_error', E'Demonstration of worker failure during a repeated run.', E'2026-11-09 10:00:01+00', E'2026-11-09 10:00:02+00', NULL);

-- Результаты отдельных тестов
INSERT INTO test_results (run_id, test_case_id, verdict, stdout, stderr, duration_ms, memory_kb)
VALUES
    (1, 1, E'accepted', E'5\n', E'', 18, 8192),
    (1, 2, E'wrong_answer', E'7\n', E'', 19, 8192),
    (1, 3, E'accepted', E'0\n', E'', 17, 8192),
    (2, 1, E'accepted', E'5\n', E'', 18, 8192),
    (2, 2, E'accepted', E'-3\n', E'', 18, 8192),
    (2, 3, E'accepted', E'0\n', E'', 16, 8192),
    (4, 5, E'accepted', E'8\n', E'', 20, 8192),
    (4, 6, E'accepted', E'', E'', 22, 9216);

-- Проверки преподавателя
INSERT INTO assessments (id, submission_id, reviewer_member_id, score, feedback, assessed_at)
VALUES
    (1, 1, 2, 8, E'Ответ верный, добавьте пример присваивания.', E'2026-11-05 12:00:00+00'),
    (2, 1, 2, 9, E'Повторная проверка после обсуждения ответа.', E'2026-11-06 12:00:00+00'),
    (3, 3, 2, 18.5, E'Файл заполнен, есть небольшая неточность.', E'2026-11-06 13:00:00+00'),
    (4, 4, 2, 30, E'Отрицательные числа обрабатываются неверно.', E'2026-11-07 10:05:00+00'),
    (5, 5, 2, 100, E'Повторная попытка проходит все тесты.', E'2026-11-07 11:00:00+00'),
    (6, 7, 2, 45, E'Код и объяснение корректны.', E'2026-11-07 12:00:00+00'),
    (7, 8, 8, 10, E'Верное объяснение ссылочной целостности.', E'2026-11-08 12:00:00+00');

-- Выбранная итоговая проверка
INSERT INTO assignment_results (assignment_id, member_id, selected_assessment_id, selected_by_member_id, selected_at)
VALUES
    (1, 4, 2, 2, E'2026-11-06 12:05:00+00'),
    (2, 4, 3, 2, E'2026-11-06 13:05:00+00'),
    (3, 4, 5, 2, E'2026-11-07 11:05:00+00'),
    (4, 6, 6, 2, E'2026-11-07 12:05:00+00'),
    (5, 9, 7, 8, E'2026-11-08 12:05:00+00');

-- Сообщения курса
INSERT INTO course_messages (id, course_id, author_member_id, reply_to_message_id, kind, created_at, deleted_at, deleted_by_member_id)
VALUES
    (1, 1, 1, NULL, E'text', E'2026-11-04 08:00:00+00', NULL, NULL),
    (2, 1, 4, 1, E'text', E'2026-11-04 10:00:00+00', NULL, NULL),
    (3, 1, 2, 1, E'poll', E'2026-11-05 08:00:00+00', NULL, NULL),
    (4, 1, 5, NULL, E'text', E'2026-11-05 09:00:00+00', E'2026-11-05 09:30:00+00', 7),
    (5, 2, 8, NULL, E'text', E'2026-11-04 08:00:00+00', NULL, NULL),
    (6, 1, 6, 3, E'text', E'2026-11-05 10:00:00+00', NULL, NULL);

-- История текста сообщений
INSERT INTO message_revisions (id, message_id, revision_no, original_locale, edited_by_member_id, created_at)
VALUES
    (1, 1, 1, E'ru', 1, E'2026-11-04 08:00:00+00'),
    (2, 1, 2, E'ru', 1, E'2026-11-04 08:30:00+00'),
    (3, 2, 1, E'ru', 4, E'2026-11-04 10:00:00+00'),
    (4, 3, 1, E'ru', 2, E'2026-11-05 08:00:00+00'),
    (5, 4, 1, E'en', 5, E'2026-11-05 09:00:00+00'),
    (6, 5, 1, E'ru', 8, E'2026-11-04 08:00:00+00'),
    (7, 6, 1, E'ru', 6, E'2026-11-05 10:00:00+00');

-- Языковые версии сообщений
INSERT INTO message_localizations (revision_id, locale_code, body, origin)
VALUES
    (1, E'ru', E'Добро пожаловать на курс!', E'original'),
    (2, E'ru', E'Добро пожаловать на курс! Начните с первого материала.', E'original'),
    (2, E'en', E'Welcome! Start with the first learning material.', E'human'),
    (3, E'ru', E'Спасибо, приступаю к заданиям.', E'original'),
    (4, E'ru', E'Какую тему разобрать на следующей встрече?', E'original'),
    (4, E'en', E'Which topic should we discuss next?', E'machine'),
    (5, E'en', E'This message was removed by a moderator.', E'original'),
    (6, E'ru', E'Здесь обсуждаем SQL и связи таблиц.', E'original'),
    (7, E'ru', E'Предлагаю подробнее разобрать циклы.', E'original');

-- Опросы
INSERT INTO polls (message_id, closes_at)
VALUES
    (3, E'2026-11-20 20:00:00+00');

-- Варианты ответа в опросе
INSERT INTO poll_options (id, poll_message_id, position)
VALUES
    (1, 3, 1),
    (2, 3, 2),
    (3, 3, 3);

-- Языковые версии вариантов
INSERT INTO poll_option_localizations (option_id, message_revision_id, locale_code, label)
VALUES
    (1, 4, E'ru', E'Условия'),
    (1, 4, E'en', E'Conditions'),
    (2, 4, E'ru', E'Циклы'),
    (2, 4, E'en', E'Loops'),
    (3, 4, E'ru', E'Функции'),
    (3, 4, E'en', E'Functions');

-- Голоса в опросе
INSERT INTO poll_votes (poll_message_id, member_id, option_id, voted_at)
VALUES
    (3, 4, 2, E'2026-11-05 09:00:00+00'),
    (3, 5, 3, E'2026-11-05 09:10:00+00'),
    (3, 6, 2, E'2026-11-05 09:20:00+00');

-- Предложения по улучшению
INSERT INTO course_suggestions (id, course_id, author_member_id, title, description, status, reviewed_by_member_id, reviewed_at, review_comment, created_at, deleted_at)
VALUES
    (1, 1, 4, E'Добавить примеры циклов', E'Нужны дополнительные примеры с while и for.', E'approved', 1, E'2026-11-07 09:00:00+00', E'Подготовим отдельный материал.', E'2026-11-05 12:00:00+00', NULL),
    (2, 1, 5, E'Добавить справочник функций', E'Краткая памятка по основным функциям Python.', E'open', NULL, NULL, NULL, E'2026-11-06 12:00:00+00', NULL),
    (3, 2, 9, E'Убрать внешние ключи из курса', E'Предлагаю пропустить раздел внешних ключей.', E'rejected', 8, E'2026-11-09 09:00:00+00', E'Тема входит в обязательную программу курса.', E'2026-11-08 12:00:00+00', NULL),
    (4, 1, 6, E'Дублирующее предложение', E'Пример логически удалённого предложения.', E'open', NULL, NULL, NULL, E'2026-11-06 13:00:00+00', E'2026-11-07 13:00:00+00');

-- Поддержка предложений
INSERT INTO suggestion_votes (suggestion_id, member_id, created_at)
VALUES
    (1, 4, E'2026-11-05 12:01:00+00'),
    (1, 5, E'2026-11-05 12:05:00+00'),
    (1, 6, E'2026-11-05 12:10:00+00'),
    (2, 4, E'2026-11-06 12:05:00+00'),
    (2, 6, E'2026-11-06 12:10:00+00'),
    (3, 9, E'2026-11-08 12:01:00+00');

-- Аудит значимых операций
INSERT INTO audit_events (id, actor_user_id, course_id, event_type, details, created_at)
VALUES
    (1, NULL, NULL, E'system.initialized', E'{"source":"demo_seed","locales":["ru","en"]}', E'2026-11-01 08:00:00+00'),
    (2, 1, NULL, E'user.course_creation_granted', E'{"target_user_id":2,"can_create_courses":true}', E'2026-11-01 08:05:00+00'),
    (3, 2, 1, E'course.created', E'{"title":"Основы программирования на Python"}', E'2026-11-02 08:00:00+00'),
    (4, 2, 1, E'course.published', E'{"course_id":1}', E'2026-11-03 08:00:00+00'),
    (5, 3, 1, E'assignment.result_selected', E'{"assignment_id":3,"member_id":4,"assessment_id":5}', E'2026-11-07 11:05:00+00'),
    (6, 1, 1, E'message.deleted', E'{"message_id":4,"reason":"demo_moderation"}', E'2026-11-05 09:30:00+00');

-- Следующие автоматические id идут после явно вставленных тестовых значений.
SELECT setval(pg_get_serial_sequence('public.users', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM users), false);
SELECT setval(pg_get_serial_sequence('public.user_sessions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM user_sessions), false);
SELECT setval(pg_get_serial_sequence('public.account_challenges', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM account_challenges), false);
SELECT setval(pg_get_serial_sequence('public.file_assets', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM file_assets), false);
SELECT setval(pg_get_serial_sequence('public.audit_events', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM audit_events), false);
SELECT setval(pg_get_serial_sequence('public.courses', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM courses), false);
SELECT setval(pg_get_serial_sequence('public.course_memberships', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM course_memberships), false);
SELECT setval(pg_get_serial_sequence('public.course_invitations', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM course_invitations), false);
SELECT setval(pg_get_serial_sequence('public.tags', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM tags), false);
SELECT setval(pg_get_serial_sequence('public.materials', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM materials), false);
SELECT setval(pg_get_serial_sequence('public.material_revisions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM material_revisions), false);
SELECT setval(pg_get_serial_sequence('public.assignments', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM assignments), false);
SELECT setval(pg_get_serial_sequence('public.assignment_revisions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM assignment_revisions), false);
SELECT setval(pg_get_serial_sequence('public.submissions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM submissions), false);
SELECT setval(pg_get_serial_sequence('public.assessments', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM assessments), false);
SELECT setval(pg_get_serial_sequence('public.programming_languages', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM programming_languages), false);
SELECT setval(pg_get_serial_sequence('public.runtime_environments', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM runtime_environments), false);
SELECT setval(pg_get_serial_sequence('public.assignment_runtimes', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM assignment_runtimes), false);
SELECT setval(pg_get_serial_sequence('public.test_cases', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM test_cases), false);
SELECT setval(pg_get_serial_sequence('public.code_runs', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM code_runs), false);
SELECT setval(pg_get_serial_sequence('public.course_messages', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM course_messages), false);
SELECT setval(pg_get_serial_sequence('public.message_revisions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM message_revisions), false);
SELECT setval(pg_get_serial_sequence('public.poll_options', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM poll_options), false);
SELECT setval(pg_get_serial_sequence('public.course_suggestions', 'id'),
    (SELECT COALESCE(MAX(id), 0) + 1 FROM course_suggestions), false);

COMMIT;
