-- +goose Up
-- +goose StatementBegin
INSERT INTO users (username, email, full_name, status) VALUES
    ('admin', 'admin@example.com', 'Administrator', 'active'),
    ('john_doe', 'john.doe@example.com', 'John Doe', 'active'),
    ('jane_smith', 'jane.smith@example.com', 'Jane Smith', 'active'),
    ('test_user', 'test@example.com', 'Test User', 'inactive');
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DELETE FROM users WHERE username IN ('admin', 'john_doe', 'jane_smith', 'test_user');
-- +goose StatementEnd

