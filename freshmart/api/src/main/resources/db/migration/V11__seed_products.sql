INSERT INTO products (product_name, category, upc, supplier_id, unit_cost, retail_price, is_food, expiration_date, reorder_threshold, reorder_quantity)
SELECT v.product_name, v.category, v.upc, s.supplier_id, v.unit_cost, v.retail_price, v.is_food,
       CURRENT_DATE + v.days_until_expiration, v.reorder_threshold, v.reorder_quantity
FROM (VALUES
    ('Whole Milk - 1 Gallon',      'Dairy',         '012345678901', 'Dairy Best Farms',     2.50, 3.99, TRUE,  12,   10, 30),
    ('Bananas - per lb',           'Produce',       '012345678902', 'Springfield Produce',  0.30, 0.69, TRUE,  7,    50, 100),
    ('White Bread',                'Bakery',        '012345678903', 'Bakery Fresh Co',      1.20, 2.49, TRUE,  9,    20, 50),
    ('Paper Towels - 6 pack',      'Household',     '012345678904', 'Household Goods Inc',  5.00, 9.99, FALSE, NULL, 15, 40),
    ('Large Eggs - Dozen',         'Dairy',         '012345678905', 'Dairy Best Farms',     1.80, 3.49, TRUE,  21,   24, 48),
    ('Cheddar Cheese - 8 oz',      'Dairy',         '012345678906', 'Dairy Best Farms',     2.10, 4.29, TRUE,  45,   12, 36),
    ('Strawberries - 1 lb',        'Produce',       '012345678907', 'Springfield Produce',  1.75, 3.99, TRUE,  3,    20, 40),
    ('Romaine Hearts - 3 pack',    'Produce',       '012345678908', 'Springfield Produce',  1.40, 3.29, TRUE,  6,    15, 30),
    ('Sourdough Loaf',             'Bakery',        '012345678909', 'Bakery Fresh Co',      2.25, 4.99, TRUE,  4,    10, 25),
    ('Blueberry Muffins - 4 pack', 'Bakery',        '012345678910', 'Bakery Fresh Co',      2.00, 4.49, TRUE,  5,    8,  20),
    ('Ground Beef 80/20 - 1 lb',   'Meat',          '012345678911', NULL,                   3.60, 5.99, TRUE,  4,    15, 30),
    ('Orange Juice - 52 oz',       'Beverages',     '012345678912', NULL,                   2.30, 4.49, TRUE,  30,   12, 24),
    ('Frozen Pizza - Pepperoni',   'Frozen',        '012345678913', NULL,                   3.10, 6.99, TRUE,  180,  10, 24),
    ('Spaghetti - 16 oz',          'Pantry',        '012345678914', NULL,                   0.70, 1.79, TRUE,  540,  20, 48),
    ('Dish Soap - 24 oz',          'Household',     '012345678915', 'Household Goods Inc',  1.60, 3.79, FALSE, NULL, 10, 24),
    ('Toothpaste - 4.8 oz',        'Personal Care', '012345678916', NULL,                   1.50, 3.99, FALSE, NULL, 10, 24)
) AS v (product_name, category, upc, supplier_name, unit_cost, retail_price, is_food, days_until_expiration, reorder_threshold, reorder_quantity)
LEFT JOIN suppliers s ON s.supplier_name = v.supplier_name
ON CONFLICT (upc) DO NOTHING;

INSERT INTO inventory (product_id, store_id, quantity_on_hand)
SELECT p.product_id, st.store_id, p.reorder_quantity
FROM products p
CROSS JOIN stores st
WHERE p.upc BETWEEN '012345678901' AND '012345678916'
ON CONFLICT (product_id, store_id) DO NOTHING;

UPDATE inventory i
SET quantity_on_hand = v.quantity_on_hand,
    sales_price_modifier = v.sales_price_modifier
FROM (VALUES
    ('012345678901', 6,  NULL::DECIMAL(5, 2)),
    ('012345678911', 4,  NULL),
    ('012345678902', 80, 29.00),
    ('012345678907', 25, 25.00)
) AS v (upc, quantity_on_hand, sales_price_modifier)
JOIN products p ON p.upc = v.upc
WHERE i.product_id = p.product_id
  AND i.store_id = 101;
