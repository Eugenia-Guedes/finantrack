
BEGIN;

-- ==========================================
-- FINANTRACK - CATEGORY MANAGEMENT
-- ==========================================

-- ==========================================
-- 1. Validação dos nomes
-- ==========================================

ALTER TABLE public.categories
ADD CONSTRAINT categories_name_length_check
CHECK (
    CHAR_LENGTH(BTRIM(name)) BETWEEN 1 AND 50
);

ALTER TABLE public.categories
ADD CONSTRAINT categories_name_trimmed_check
CHECK (
    name = BTRIM(name)
);

-- ==========================================
-- 2. Validação dos ícones
-- ==========================================

ALTER TABLE public.categories
ADD CONSTRAINT categories_icon_length_check
CHECK (
    CHAR_LENGTH(icon) BETWEEN 1 AND 50
);

ALTER TABLE public.categories
ADD CONSTRAINT categories_icon_format_check
CHECK (
    icon ~ '^[a-z][a-z0-9_]*$'
);

-- ==========================================
-- 3. Validação das cores
-- ==========================================

ALTER TABLE public.categories
ADD CONSTRAINT categories_color_format_check
CHECK (
    color ~ '^#[0-9A-Fa-f]{6}$'
);

-- ==========================================
-- 4. Prevenção de nomes duplicados
-- ==========================================

CREATE UNIQUE INDEX categories_normalized_name_unique
ON public.categories (
    user_id,
    LOWER(BTRIM(name)),
    type
);

-- ==========================================
-- 5. Restringir permissões de cadastro
-- ==========================================

REVOKE INSERT
ON TABLE public.categories
FROM authenticated;

GRANT INSERT (
    user_id,
    name,
    type,
    icon,
    color
)
ON TABLE public.categories
TO authenticated;

-- ==========================================
-- 6. Restringir permissões de atualização
-- ==========================================

REVOKE UPDATE
ON TABLE public.categories
FROM authenticated;

GRANT UPDATE (
    name,
    icon,
    color
)
ON TABLE public.categories
TO authenticated;

-- ==========================================
-- 7. Proteger categorias padrão na criação
-- ==========================================

DROP POLICY IF EXISTS "categories_insert_own"
ON public.categories;

CREATE POLICY "categories_insert_own"
ON public.categories
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
    AND is_default = FALSE
);

-- ==========================================
-- 8. Proteger categorias padrão na exclusão
-- ==========================================

DROP POLICY IF EXISTS "categories_delete_own"
ON public.categories;

CREATE POLICY "categories_delete_own"
ON public.categories
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
    AND is_default = FALSE
);

-- ==========================================
-- 9. Índices para integridade referencial
-- ==========================================

CREATE INDEX IF NOT EXISTS idx_budgets_category_id
ON public.budgets(category_id);

CREATE INDEX IF NOT EXISTS idx_recurring_category_id
ON public.recurring_transactions(category_id);

COMMIT;
