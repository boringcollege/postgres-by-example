-- 添加列（ADD COLUMN），新列排在末尾
ALTER TABLE products ADD COLUMN description text;

-- 添加带默认值的列（从 PG 11 起，常量默认值的开销很小）
ALTER TABLE products ADD COLUMN sku text NOT NULL DEFAULT '';

-- 重命名列
ALTER TABLE products RENAME COLUMN description TO short_desc;

-- 更改列类型（需要显式转换时用 USING）
ALTER TABLE products ALTER COLUMN sku TYPE varchar(40);

-- 给现有表添加约束
ALTER TABLE products ADD CONSTRAINT sku_format CHECK (sku ~ '^[A-Z0-9-]*$');

-- 删除列
ALTER TABLE products DROP COLUMN short_desc;

-- 重命名表，再改回原名
ALTER TABLE products RENAME TO products_old;
ALTER TABLE products_old RENAME TO products;

SELECT tablename FROM pg_tables WHERE tablename = 'products';
