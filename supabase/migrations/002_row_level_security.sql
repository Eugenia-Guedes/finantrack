
BEGIN;

-- ==========================================
-- FINANTRACK - ROW LEVEL SECURITY
-- ==========================================

-- Remover permissões anteriores

REVOKE ALL ON TABLE
    public.profiles,
    public.categories,
    public.transactions,
    public.goals,
    public.budgets,
    public.recurring_transactions
FROM PUBLIC, anon, authenticated;

-- Permissões para usuários autenticados

GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT, UPDATE
ON public.profiles
TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE
    public.categories,
    public.transactions,
    public.goals,
    public.budgets,
    public.recurring_transactions
TO authenticated;

-- ==========================================
-- 1. PROFILES
-- ==========================================

CREATE POLICY "profiles_select_own"
ON public.profiles
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = id
);

CREATE POLICY "profiles_update_own"
ON public.profiles
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = id
)
WITH CHECK (
    (SELECT auth.uid()) = id
);

-- ==========================================
-- 2. CATEGORIES
-- ==========================================

CREATE POLICY "categories_select_own"
ON public.categories
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "categories_insert_own"
ON public.categories
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "categories_update_own"
ON public.categories
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
)
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "categories_delete_own"
ON public.categories
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

-- ==========================================
-- 3. TRANSACTIONS
-- ==========================================

CREATE POLICY "transactions_select_own"
ON public.transactions
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "transactions_insert_own"
ON public.transactions
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "transactions_update_own"
ON public.transactions
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
)
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "transactions_delete_own"
ON public.transactions
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

-- ==========================================
-- 4. GOALS
-- ==========================================

CREATE POLICY "goals_select_own"
ON public.goals
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "goals_insert_own"
ON public.goals
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "goals_update_own"
ON public.goals
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
)
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "goals_delete_own"
ON public.goals
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

-- ==========================================
-- 5. BUDGETS
-- ==========================================

CREATE POLICY "budgets_select_own"
ON public.budgets
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "budgets_insert_own"
ON public.budgets
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "budgets_update_own"
ON public.budgets
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
)
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "budgets_delete_own"
ON public.budgets
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

-- ==========================================
-- 6. RECURRING TRANSACTIONS
-- ==========================================

CREATE POLICY "recurring_transactions_select_own"
ON public.recurring_transactions
FOR SELECT
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "recurring_transactions_insert_own"
ON public.recurring_transactions
FOR INSERT
TO authenticated
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "recurring_transactions_update_own"
ON public.recurring_transactions
FOR UPDATE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
)
WITH CHECK (
    (SELECT auth.uid()) = user_id
);

CREATE POLICY "recurring_transactions_delete_own"
ON public.recurring_transactions
FOR DELETE
TO authenticated
USING (
    (SELECT auth.uid()) = user_id
);

COMMIT;