Создаём таблицы
-- =====================================
-- SHAREWARE - БАЗА ДАННЫХ
-- =====================================

-- 1. Пользователи
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(100),
    role VARCHAR(20) DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Категории вещей
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

-- 3. Вещи
CREATE TABLE items (
    item_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    category_id INT REFERENCES categories(category_id),
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price_per_day DECIMAL(10,2) NOT NULL,
    city VARCHAR(100),
    status VARCHAR(30) DEFAULT 'available'
);

-- 4. Фотографии вещей
CREATE TABLE item_photos (
    photo_id SERIAL PRIMARY KEY,
    item_id INT REFERENCES items(item_id) ON DELETE CASCADE,
    photo_url TEXT NOT NULL
);

-- 5. Бронирования
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    item_id INT REFERENCES items(item_id),
    renter_id INT REFERENCES users(user_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    status VARCHAR(30) DEFAULT 'pending'
);

-- 6. Платежи
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INT REFERENCES bookings(booking_id),
    amount DECIMAL(10,2) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) DEFAULT 'pending'
);

-- 7. Отзывы
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    booking_id INT REFERENCES bookings(booking_id),
    author_id INT REFERENCES users(user_id),
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Сообщения чата
CREATE TABLE messages (
    message_id SERIAL PRIMARY KEY,
    sender_id INT REFERENCES users(user_id),
    receiver_id INT REFERENCES users(user_id),
    message_text TEXT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

Создаём индексы

-- Индексы для поиска объявлений
CREATE INDEX IF NOT EXISTS idx_items_name
ON items(name);

CREATE INDEX IF NOT EXISTS idx_items_city
ON items(city);

CREATE INDEX IF NOT EXISTS idx_items_category
ON items(category_id);

-- Индекс для поиска бронирований
CREATE INDEX IF NOT EXISTS idx_bookings_renter
ON bookings(renter_id);

CREATE INDEX IF NOT EXISTS idx_bookings_item
ON bookings(item_id);

-- Индекс для поиска сообщений
CREATE INDEX IF NOT EXISTS idx_messages_sender
ON messages(sender_id);

Добавляем ограничения целостности

-- Проверка роли пользователя
ALTER TABLE users
ADD CONSTRAINT check_user_role
CHECK (role IN ('user', 'admin'));

-- Проверка цены вещи
ALTER TABLE items
ADD CONSTRAINT check_item_price
CHECK (price_per_day > 0);

-- Проверка статуса вещи
ALTER TABLE items
ADD CONSTRAINT check_item_status
CHECK (status IN ('available', 'unavailable', 'rented'));

-- Проверка дат бронирования
ALTER TABLE bookings
ADD CONSTRAINT check_booking_dates
CHECK (end_date >= start_date);

-- Проверка стоимости бронирования
ALTER TABLE bookings
ADD CONSTRAINT check_booking_price
CHECK (total_price >= 0);

-- Проверка статуса бронирования
ALTER TABLE bookings
ADD CONSTRAINT check_booking_status
CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed'));

-- Проверка суммы платежа
ALTER TABLE payments
ADD CONSTRAINT check_payment_amount
CHECK (amount >= 0);

-- Проверка статуса платежа
ALTER TABLE payments
ADD CONSTRAINT check_payment_status
CHECK (status IN ('pending', 'paid', 'refunded', 'failed'));
