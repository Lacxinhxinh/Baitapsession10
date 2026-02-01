CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0)
);

CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  
    IF TG_OP = 'INSERT' THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

 
    ELSIF TG_OP = 'UPDATE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;


    ELSIF TG_OP = 'DELETE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        RETURN OLD;
    END IF;
END;
$$;

CREATE TRIGGER trg_update_stock
AFTER INSERT OR UPDATE OR DELETE
ON orders
FOR EACH

EXECUTE FUNCTION update_product_stock();



INSERT INTO products(name, stock)
VALUES ('Laptop', 50);

INSERT INTO orders(product_id, quantity)
VALUES (1, 5);

SELECT * FROM products;

UPDATE orders
SET quantity = 8
WHERE id = 1;

SELECT * FROM products;

DELETE FROM orders
WHERE id = 1;

SELECT * FROM products;