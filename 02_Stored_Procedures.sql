-- This is my update_stock procedure for the assignment
-- It updates the UnitsInStock in the Products table for a given product ID
-- Added a cool alert if stock goes below 5 units

CREATE OR REPLACE PROCEDURE northwind.update_stock(product_id INT, quantity INT)
AS $$
BEGIN
    -- Checking if the quantity is negative, doesn’t allow it
    IF quantity < 0 THEN
        RAISE NOTICE 'Oops, can’t add negative stock for product %!', product_id;
        RETURN;
    END IF;

    -- Updating the UnitsInStock for the given product
    UPDATE northwind.products
    SET UnitsInStock = UnitsInStock + quantity
    WHERE ProductID = product_id;

    -- Creative alert: notify if stock drops below 5
    IF (SELECT UnitsInStock FROM northwind.products WHERE ProductID = product_id) < 5 THEN
        RAISE NOTICE 'Warning: Product % stock is low (below 5 units)!', product_id;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        -- Catching any errors and lets you know
        RAISE NOTICE 'Error updating stock for product %: %', product_id, SQLERRM;
END;
$$ LANGUAGE plpgsql;

-- Testing the procedure with product ID 11 and quantity 10 as required
CALL northwind.update_stock(11, 10);