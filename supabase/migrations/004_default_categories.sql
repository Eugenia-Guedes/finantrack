
BEGIN;

-- ==========================================
-- FINANTRACK - DEFAULT CATEGORIES
-- ==========================================

CREATE OR REPLACE FUNCTION public.create_default_categories(
    p_user_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN

    INSERT INTO public.categories (
        user_id,
        name,
        type,
        icon,
        color,
        is_default
    )
    VALUES

    -- RECEITAS

    (
        p_user_id, 'Salário',
        'income', 'wallet', '#10B981', TRUE
    ),
    (
        p_user_id, 'Freelance',
        'income', 'work', '#059669', TRUE
    ),
    (
        p_user_id, 'Investimentos',
        'income', 'trending_up', '#14B8A6', TRUE
    ),
    (
        p_user_id, 'Vendas',
        'income', 'shopping_bag', '#22C55E', TRUE
    ),
    (
        p_user_id, 'Presentes',
        'income', 'card_giftcard', '#84CC16', TRUE
    ),
    (
        p_user_id, 'Outras receitas',
        'income', 'add_circle', '#64748B', TRUE
    ),

    -- DESPESAS

    (
        p_user_id, 'Moradia',
        'expense', 'home', '#059669', TRUE
    ),
    (
        p_user_id, 'Alimentação',
        'expense', 'restaurant', '#3B82F6', TRUE
    ),
    (
        p_user_id, 'Transporte',
        'expense', 'directions_car', '#F59E0B', TRUE
    ),
    (
        p_user_id, 'Saúde',
        'expense', 'favorite', '#EF4444', TRUE
    ),
    (
        p_user_id, 'Educação',
        'expense', 'school', '#8B5CF6', TRUE
    ),
    (
        p_user_id, 'Lazer',
        'expense', 'sports_esports', '#EC4899', TRUE
    ),
    (
        p_user_id, 'Compras',
        'expense', 'shopping_cart', '#F97316', TRUE
    ),
    (
        p_user_id, 'Assinaturas',
        'expense', 'subscriptions', '#06B6D4', TRUE
    ),
    (
        p_user_id, 'Contas e serviços',
        'expense', 'receipt_long', '#6366F1', TRUE
    ),
    (
        p_user_id, 'Impostos',
        'expense', 'account_balance', '#64748B', TRUE
    ),
    (
        p_user_id, 'Viagens',
        'expense', 'flight', '#14B8A6', TRUE
    ),
    (
        p_user_id, 'Outras despesas',
        'expense', 'remove_circle', '#94A3B8', TRUE
    )

    ON CONFLICT (user_id, name, type)
    DO NOTHING;

END;
$$;

-- ==========================================
-- Criação automática após inserir perfil
-- ==========================================

CREATE OR REPLACE FUNCTION public.handle_new_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    PERFORM public.create_default_categories(NEW.id);

    RETURN NEW;
END;
$$;

CREATE TRIGGER on_profile_created
AFTER INSERT ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_profile();

-- ==========================================
-- Proteção das funções internas
-- ==========================================

REVOKE ALL ON FUNCTION
    public.create_default_categories(UUID)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION
    public.handle_new_profile()
FROM PUBLIC, anon, authenticated;

-- ==========================================
-- Criar perfis para usuários preexistentes
-- ==========================================

INSERT INTO public.profiles (
    id,
    full_name,
    avatar_url
)
SELECT
    id,
    COALESCE(
        raw_user_meta_data ->> 'full_name',
        ''
    ),
    raw_user_meta_data ->> 'avatar_url'
FROM auth.users
ON CONFLICT (id) DO NOTHING;

-- Criar categorias para perfis preexistentes

SELECT public.create_default_categories(id)
FROM public.profiles;

COMMIT;
