
BEGIN;

-- ==========================================
-- FINANTRACK - EXTENDED RLS SECURITY TESTS
-- ==========================================

SELECT set_config(
    'finantrack.test_user_1',
    (
        SELECT id::text
        FROM auth.users
        WHERE email = 'teste1@example.com'
    ),
    true
);

SELECT set_config(
    'finantrack.test_user_2',
    (
        SELECT id::text
        FROM auth.users
        WHERE email = 'teste2@example.com'
    ),
    true
);

-- Validar usuários de teste

DO $$
BEGIN
    IF NULLIF(
        current_setting('finantrack.test_user_1', true),
        ''
    ) IS NULL
    OR NULLIF(
        current_setting('finantrack.test_user_2', true),
        ''
    ) IS NULL THEN
        RAISE EXCEPTION 'Usuários de teste não encontrados';
    END IF;
END;
$$;

-- ==========================================
-- Criar registros temporários
-- ==========================================

-- Metas financeiras

INSERT INTO public.goals (
    user_id,
    name,
    target_amount,
    current_amount
)
SELECT
    id,
    'Meta temporária RLS',
    10000.00,
    1000.00
FROM public.profiles
WHERE id IN (
    current_setting('finantrack.test_user_1')::uuid,
    current_setting('finantrack.test_user_2')::uuid
);

-- Orçamentos

INSERT INTO public.budgets (
    user_id,
    category_id,
    amount,
    month,
    year
)
SELECT
    user_id,
    id,
    1500.00,
    12,
    2099
FROM public.categories
WHERE name = 'Alimentação'
AND type = 'expense'
AND user_id IN (
    current_setting('finantrack.test_user_1')::uuid,
    current_setting('finantrack.test_user_2')::uuid
);

-- Transações recorrentes

INSERT INTO public.recurring_transactions (
    user_id,
    category_id,
    description,
    amount,
    type,
    frequency,
    start_date,
    next_execution_date
)
SELECT
    user_id,
    id,
    'Recorrência temporária RLS',
    100.00,
    'expense',
    'monthly',
    CURRENT_DATE,
    CURRENT_DATE
FROM public.categories
WHERE name = 'Alimentação'
AND type = 'expense'
AND user_id IN (
    current_setting('finantrack.test_user_1')::uuid,
    current_setting('finantrack.test_user_2')::uuid
);

-- ==========================================
-- Simular autenticação do usuário 1
-- ==========================================

SET LOCAL ROLE authenticated;

SELECT set_config(
    'request.jwt.claim.sub',
    current_setting('finantrack.test_user_1'),
    true
);

DO $$
DECLARE
    v_user_1 UUID :=
        current_setting('finantrack.test_user_1')::uuid;

    v_user_2 UUID :=
        current_setting('finantrack.test_user_2')::uuid;

    v_table TEXT;
    v_count INTEGER;

BEGIN

    IF auth.uid() IS DISTINCT FROM v_user_1 THEN
        RAISE EXCEPTION 'Identidade autenticada incorreta';
    END IF;

    FOREACH v_table IN ARRAY ARRAY[
        'goals',
        'budgets',
        'recurring_transactions'
    ]
    LOOP

        -- TESTE 1: Consultar registros próprios

        EXECUTE format(
            'SELECT COUNT(*) FROM public.%I
             WHERE user_id = $1',
            v_table
        )
        INTO v_count
        USING v_user_1;

        IF v_count < 1 THEN
            RAISE EXCEPTION
                'FALHA: consulta própria em %',
                v_table;
        END IF;

        RAISE NOTICE
            'PASSOU: consulta própria em %',
            v_table;

        -- TESTE 2: Bloquear consulta alheia

        EXECUTE format(
            'SELECT COUNT(*) FROM public.%I
             WHERE user_id = $1',
            v_table
        )
        INTO v_count
        USING v_user_2;

        IF v_count <> 0 THEN
            RAISE EXCEPTION
                'FALHA: consulta alheia em %',
                v_table;
        END IF;

        RAISE NOTICE
            'PASSOU: bloqueio de consulta alheia em %',
            v_table;

        -- TESTE 3: Bloquear atualização alheia

        EXECUTE format(
            'UPDATE public.%I
             SET updated_at = NOW()
             WHERE user_id = $1',
            v_table
        )
        USING v_user_2;

        GET DIAGNOSTICS v_count = ROW_COUNT;

        IF v_count <> 0 THEN
            RAISE EXCEPTION
                'FALHA: atualização alheia em %',
                v_table;
        END IF;

        RAISE NOTICE
            'PASSOU: bloqueio de atualização alheia em %',
            v_table;

        -- TESTE 4: Bloquear transferência de propriedade

        BEGIN

            EXECUTE format(
                'UPDATE public.%I
                 SET user_id = $1
                 WHERE user_id = $2',
                v_table
            )
            USING v_user_2, v_user_1;

            RAISE EXCEPTION
                'FALHA: transferência de propriedade em %',
                v_table;

        EXCEPTION
            WHEN insufficient_privilege THEN
                RAISE NOTICE
                    'PASSOU: bloqueio de transferência em %',
                    v_table;
        END;

        -- TESTE 5: Bloquear exclusão alheia

        EXECUTE format(
            'DELETE FROM public.%I
             WHERE user_id = $1',
            v_table
        )
        USING v_user_2;

        GET DIAGNOSTICS v_count = ROW_COUNT;

        IF v_count <> 0 THEN
            RAISE EXCEPTION
                'FALHA: exclusão alheia em %',
                v_table;
        END IF;

        RAISE NOTICE
            'PASSOU: bloqueio de exclusão alheia em %',
            v_table;

    END LOOP;

    RAISE NOTICE '==================================';
    RAISE NOTICE '15 TESTES COMPLEMENTARES APROVADOS';
    RAISE NOTICE '==================================';

END;
$$;

RESET ROLE;

SELECT
    '15 testes complementares aprovados'
    AS resultado;

ROLLBACK;