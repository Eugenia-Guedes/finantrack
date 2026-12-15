
BEGIN;

-- ==========================================
-- FINANTRACK - INITIAL DATABASE SCHEMA
-- ==========================================

-- 1. Perfis dos usuários

CREATE TABLE public.profiles (
    id UUID PRIMARY KEY
        REFERENCES auth.users(id) ON DELETE CASCADE,

    full_name TEXT NOT NULL DEFAULT '',
    avatar_url TEXT,
    currency VARCHAR(3) NOT NULL DEFAULT 'BRL',

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Categorias financeiras

CREATE TABLE public.categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,

    name TEXT NOT NULL,
    type TEXT NOT NULL
        CHECK (type IN ('income', 'expense')),

    icon TEXT NOT NULL DEFAULT 'category',
    color TEXT NOT NULL DEFAULT '#059669',

    is_default BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (user_id, name, type),
    UNIQUE (id, user_id, type),

    CHECK (char_length(trim(name)) > 0)
);

-- 3. Transações financeiras

CREATE TABLE public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,

    category_id UUID NOT NULL,

    description TEXT NOT NULL,

    amount NUMERIC(14, 2) NOT NULL
        CHECK (amount > 0),

    type TEXT NOT NULL
        CHECK (type IN ('income', 'expense')),

    transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,

    notes TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (category_id, user_id, type)
        REFERENCES public.categories(id, user_id, type),

    CHECK (char_length(trim(description)) > 0)
);

-- 4. Metas financeiras

CREATE TABLE public.goals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,

    name TEXT NOT NULL,
    description TEXT,

    target_amount NUMERIC(14, 2) NOT NULL
        CHECK (target_amount > 0),

    current_amount NUMERIC(14, 2) NOT NULL DEFAULT 0
        CHECK (current_amount >= 0),

    target_date DATE,

    icon TEXT NOT NULL DEFAULT 'flag',
    color TEXT NOT NULL DEFAULT '#059669',

    status TEXT NOT NULL DEFAULT 'active'
        CHECK (
            status IN (
                'active',
                'completed',
                'cancelled'
            )
        ),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (char_length(trim(name)) > 0)
);

-- 5. Orçamentos mensais

CREATE TABLE public.budgets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,

    category_id UUID NOT NULL,

    category_type TEXT NOT NULL DEFAULT 'expense'
        CHECK (category_type = 'expense'),

    amount NUMERIC(14, 2) NOT NULL
        CHECK (amount > 0),

    month INTEGER NOT NULL
        CHECK (month BETWEEN 1 AND 12),

    year INTEGER NOT NULL
        CHECK (year BETWEEN 1900 AND 9999),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (category_id, user_id, category_type)
        REFERENCES public.categories(id, user_id, type),

    UNIQUE (user_id, category_id, month, year)
);

-- 6. Transações recorrentes

CREATE TABLE public.recurring_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,

    category_id UUID NOT NULL,

    description TEXT NOT NULL,

    amount NUMERIC(14, 2) NOT NULL
        CHECK (amount > 0),

    type TEXT NOT NULL
        CHECK (type IN ('income', 'expense')),

    frequency TEXT NOT NULL
        CHECK (
            frequency IN (
                'daily',
                'weekly',
                'monthly',
                'yearly'
            )
        ),

    start_date DATE NOT NULL,
    end_date DATE,
    next_execution_date DATE NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    notes TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (category_id, user_id, type)
        REFERENCES public.categories(id, user_id, type),

    CHECK (char_length(trim(description)) > 0),

    CHECK (
        end_date IS NULL
        OR end_date >= start_date
    ),

    CHECK (next_execution_date >= start_date)
);

-- ==========================================
-- ÍNDICES
-- ==========================================

CREATE INDEX idx_categories_user_id
    ON public.categories(user_id);

CREATE INDEX idx_transactions_user_id
    ON public.transactions(user_id);

CREATE INDEX idx_transactions_category_id
    ON public.transactions(category_id);

CREATE INDEX idx_transactions_user_date
    ON public.transactions(user_id, transaction_date DESC);

CREATE INDEX idx_transactions_user_type
    ON public.transactions(user_id, type);

CREATE INDEX idx_goals_user_id
    ON public.goals(user_id);

CREATE INDEX idx_budgets_user_period
    ON public.budgets(user_id, year, month);

CREATE INDEX idx_recurring_user_id
    ON public.recurring_transactions(user_id);

CREATE INDEX idx_recurring_next_execution
    ON public.recurring_transactions(
        next_execution_date
    )
    WHERE is_active = TRUE;

-- ==========================================
-- SEGURANÇA INICIAL
-- ==========================================

ALTER TABLE public.profiles
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.categories
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.transactions
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.goals
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.budgets
    ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.recurring_transactions
    ENABLE ROW LEVEL SECURITY;

COMMIT;