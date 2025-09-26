-- This is my cursor block to process order totals
-- It loops through all orders and calculates totals using calculate_order_total
-- Added a fun flag for orders over $500 to highlight big sales

DO $$
    DECLARE
        order_cursor CURSOR FOR SELECT OrderID FROM northwind.orders;
        current_order INT;
        order_total NUMERIC(10, 2);
    BEGIN
        -- Opening the cursor to loop through all orders
        OPEN order_cursor;

        LOOP
            -- Fetching the next order ID
            FETCH order_cursor INTO current_order;
            EXIT WHEN NOT FOUND;

            -- Calculating the total for the current order
            order_total := northwind.calculate_order_total(current_order);

            -- Displaying the order total
            RAISE NOTICE 'Order % total: $%', current_order, order_total;

            -- Flag high-value orders
            IF order_total > 500.00 THEN
                RAISE NOTICE 'Wow, Order % is a big sale (over $500)!', current_order;
            END IF;
        END LOOP;

        -- Closing the cursor
        CLOSE order_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            -- Catches any errors and notify
            RAISE NOTICE 'Error processing orders: %', SQLERRM;
    END;
$$;