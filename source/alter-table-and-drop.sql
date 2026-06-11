-- ADD COLUMN
ALTER TABLE products ADD COLUMN description text;

-- ADD COLUMN with default
ALTER TABLE products ADD COLUMN sku text NOT NULL DEFAULT '';

-- Rename a column
ALTER TABLE products RENAME COLUMN description TO short_desc;

-- Change a column type
ALTER TABLE products ALTER COLUMN sku TYPE varchar(40);

-- Add a constraint
ALTER TABLE products ADD CONSTRAINT sku_format CHECK (sku ~ '^[A-Z0-9-]*$');

-- Drop a column
ALTER TABLE products DROP COLUMN short_desc;

-- Rename the table itself, then put it back
ALTER TABLE products RENAME TO products_old;
ALTER TABLE products_old RENAME TO products;

SELECT tablename FROM pg_tables WHERE tablename = 'products';
