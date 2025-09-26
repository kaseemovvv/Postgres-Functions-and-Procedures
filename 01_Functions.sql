-- This is my calculate_order_total function for the given practical task
-- It calculates the total cost of an order using UnitPrice * Quantity * (1 - Discount) from order_details
-- Added a 2% bonus for orders over $100 to make it interesting

CREATE OR REPLACE FUNCTION northwind.calculate_order_total(order_id INT)
    RETURNS numeric(10, 2) AS $$
DECLARE
    total_cost numeric(10, 2) := 0.00; -- Starts with zero for the total
BEGIN
    -- For calculating the sum of all items in the order
    SELECT COALESCE(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 0.00) INTO total_cost
    FROM northwind.order_details od
    WHERE od.OrderID = order_id;

    -- Adding a 2% bonus if the order is over $100
    IF total_cost > 100.00 THEN
        total_cost := total_cost * 1.02;
    END IF;

    -- Returning the total, rounded to 2 decimal places
    RETURN ROUND(total_cost, 2);
EXCEPTION
    WHEN OTHERS THEN
        -- If something goes wrong, shows an error message and return 0
        RAISE NOTICE 'Error with order %: %', order_id, SQLERRM;
        RETURN 0.00;
END;
$$ LANGUAGE plpgsql;

-- Testing the function with order ID 1 as required
DO $$
    BEGIN
        RAISE NOTICE 'Total for Order 1: $%', northwind.calculate_order_total(1);
    END;
$$;