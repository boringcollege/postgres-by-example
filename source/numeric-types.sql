-- Integer family
SELECT 1::smallint AS s, 1::integer AS i, 1000000::bigint AS b;

-- What does an unannotated literal parse to?
SELECT pg_typeof(1) AS literal_int_type;

-- Exact decimal
SELECT 3.14::numeric(4, 2) AS pi, 12345.67::numeric(7, 2) AS money;

-- Unconstrained numeric is exact
SELECT '0.1'::numeric + '0.2'::numeric AS exact;

-- Floats are approximate
SELECT 0.1::double precision + 0.2::double precision AS approximate;

-- Useful generator
SELECT generate_series(1, 5) AS n;
