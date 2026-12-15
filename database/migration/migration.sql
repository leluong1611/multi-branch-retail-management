-- Migration Script

BEGIN;

-- Create Branch Table
CREATE TABLE branch (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    address TEXT NOT NULL,
    phone VARCHAR(20) UNIQUE
);

-- Other tables are created here

COMMIT;
