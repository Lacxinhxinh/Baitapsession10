CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    position VARCHAR(50),
    salary NUMERIC
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,
    operation VARCHAR(10),
    old_data JSONB,
    new_data JSONB,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_employee_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log(
            employee_id,
            operation,
            old_data,
            new_data,
            change_time
        )
        VALUES (
            NEW.id,
            TG_OP,
            NULL,
            to_jsonb(NEW),
            CURRENT_TIMESTAMP
        );

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO employees_log(
            employee_id,
            operation,
            old_data,
            new_data,
            change_time
        )
        VALUES (
            NEW.id,
            TG_OP,
            to_jsonb(OLD),
            to_jsonb(NEW),
            CURRENT_TIMESTAMP
        );

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log(
            employee_id,
            operation,
            old_data,
            new_data,
            change_time
        )
        VALUES (
            OLD.id,
            TG_OP,
            to_jsonb(OLD),
            NULL,
            CURRENT_TIMESTAMP
        );

        RETURN OLD;
    END IF;
END;
$$;

CREATE TRIGGER trg_log_employees
AFTER INSERT OR UPDATE OR DELETE
ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

INSERT INTO employees(name, position, salary)
VALUES ('Nam', 'Developer', 1500);