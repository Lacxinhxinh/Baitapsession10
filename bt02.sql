CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    credit_limit NUMERIC
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_amount NUMERIC
);

CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_limit NUMERIC;
BEGIN
    SELECT credit_limit
    INTO v_limit
    FROM customers
    WHERE id = NEW.customer_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Customer % not found', NEW.customer_id;
    END IF;

    IF NEW.order_amount > v_limit THEN
        RAISE EXCEPTION
            'Order amount % exceeds credit limit % for customer %',
            NEW.order_amount, v_limit, NEW.customer_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_credit
BEFORE INSERT
ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();


INSERT INTO customers(name, credit_limit)
VALUES
 ('Alice', 1000),
 ('Bob', 300);

