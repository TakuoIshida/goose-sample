-- +goose Up
-- +goose StatementBegin
INSERT INTO posts (user_id, title, content, status, published_at) 
SELECT 
    u.id,
    'Welcome to the Platform',
    'This is a welcome post for all new users. We hope you enjoy your experience!',
    'published',
    CURRENT_TIMESTAMP
FROM users u WHERE u.username = 'admin'
LIMIT 1;
-- +goose StatementEnd

-- +goose StatementBegin
INSERT INTO posts (user_id, title, content, status, published_at) 
SELECT 
    u.id,
    'Getting Started Guide',
    'Here is a comprehensive guide to help you get started with our platform. Follow these steps...',
    'published',
    CURRENT_TIMESTAMP
FROM users u WHERE u.username = 'admin'
LIMIT 1;
-- +goose StatementEnd

-- +goose StatementBegin
INSERT INTO posts (user_id, title, content, status) 
SELECT 
    u.id,
    'My First Draft Post',
    'This is my first draft post. Still working on it!',
    'draft'
FROM users u WHERE u.username = 'john_doe'
LIMIT 1;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DELETE FROM posts WHERE title IN ('Welcome to the Platform', 'Getting Started Guide', 'My First Draft Post');
-- +goose StatementEnd

