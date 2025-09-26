-- This is my trigger setup for logging price updates
-- It tracks changes to UnitPrice in the Products table
-- Added a feature to log the percentage change in price

-- Creating the log table to store price update history
CREATE TABLE northwind.price_update_log (
                                            log_id SERIAL PRIMARY KEY,
                                            product_id INT,
                                            old_price NUMERIC(10, 2),
                                            new_price NUMERIC(10, 2),
                                            update_date TIMESTAMP,
                                            price_change_percent NUMERIC(5, 2) -- New field for percentage change
);

-- Creating the trigger function to log price updates
CREATE OR REPLACE FUNCTION northwind.log_price_update()
    RETURNS TRIGGER AS $$
BEGIN
    -- Inserting a record into price_update_log when UnitPrice changes
    INSERT INTO northwind.price_update_log (product_id, old_price, new_price, update_date, price_change_percent)
    VALUES (NEW.ProductID, OLD.UnitPrice, NEW.UnitPrice, CURRENT_TIMESTAMP,
            ROUND(((NEW.UnitPrice - OLD.UnitPrice) / OLD.UnitPrice * 100)::NUMERIC, 2));

    RETURN NEW; -- Allows the update to proceed
EXCEPTION
    WHEN OTHERS THEN
        -- Catches any errors and notify
        RAISE NOTICE 'Error logging price update for product %: %', NEW.ProductID, SQLERRM;
        RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Attaching the trigger to the Products table
CREATE TRIGGER log_price_update
    AFTER UPDATE OF UnitPrice ON northwind.products
    FOR EACH ROW EXECUTE FUNCTION northwind.log_price_update();

-- Testing the trigger by updating UnitPrice for product ID 11
UPDATE northwind.products
SET UnitPrice = UnitPrice + 5
WHERE ProductID = 11;

-- Verification for the log entry
SELECT * FROM northwind.price_update_log WHERE product_id = 11;