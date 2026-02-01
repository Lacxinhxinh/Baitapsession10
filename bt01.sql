CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC,
    last_modified TIMESTAMP
);

CREATE OR REPLACE FUNCTION update_last_modified()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.last_modified := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_update_last_modified
BEFORE UPDATE
ON products
FOR EACH ROW
EXECUTE FUNCTION update_last_modified();

INSERT INTO products(name, price)
VALUES
 ('Keyboard', 500),
 ('Mouse', 200);