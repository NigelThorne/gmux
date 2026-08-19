-- +goose Up
ALTER TABLE local_sessions ADD COLUMN subproject TEXT NOT NULL DEFAULT '';

-- +goose Down
ALTER TABLE local_sessions DROP COLUMN subproject;
