-- Практическая работа: два триггера MySQL (BEFORE INSERT и AFTER INSERT)
-- Откройте MySQL Workbench, выберите нужную схему и выполните весь скрипт.

-- 1. Таблица, в которую добавляются пользователи
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Таблица для журнала действий
CREATE TABLE IF NOT EXISTS users_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    action_name VARCHAR(30) NOT NULL,
    user_name VARCHAR(100) NOT NULL,
    user_email VARCHAR(150) NOT NULL,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Если запускаете скрипт повторно, удаляем старые версии триггеров.
DROP TRIGGER IF EXISTS users_before_insert;
DROP TRIGGER IF EXISTS users_after_insert;

DELIMITER //

-- Триггер №1: BEFORE INSERT
-- Срабатывает до добавления пользователя:
-- удаляет лишние пробелы в имени и приводит email к нижнему регистру.
CREATE TRIGGER users_before_insert
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    SET NEW.name = TRIM(NEW.name);
    SET NEW.email = LOWER(TRIM(NEW.email));
END//

-- Триггер №2: AFTER INSERT
-- Срабатывает после добавления пользователя:
-- записывает информацию о добавленной записи в журнал.
CREATE TRIGGER users_after_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO users_log (user_id, action_name, user_name, user_email)
    VALUES (NEW.id, 'INSERT', NEW.name, NEW.email);
END//

DELIMITER ;

-- 3. Проверка работы триггеров
-- После INSERT имя будет без пробелов по краям, email станет строчным.
INSERT INTO users (name, email)
VALUES ('  Иван Иванов  ', '  IVAN@EXAMPLE.COM  ');

-- Здесь можно увидеть обработанные данные:
SELECT * FROM users;

-- Здесь появится запись, автоматически созданная AFTER INSERT:
SELECT * FROM users_log;

-- Проверка: список созданных триггеров
SHOW TRIGGERS;
