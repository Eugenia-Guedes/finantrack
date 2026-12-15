
BEGIN;

-- ==========================================
-- FINANTRACK - RLS SECURITY TESTS
-- ==========================================

-- Identificar os usuários de teste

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

-- Validar a existência dos usuários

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

-- Criar transações temporárias para os dois usuários

INSERT INTO public.transactions (
    user_id,
    category_id,
    description,
    amount,
    type
)
SELECT
    user_id,
    id,
    'Transação temporária RLS',
    100.00,
    'expense'
FROM public.categories
WHERE name = 'Alimentação'
AND type = 'expense'
AND user_id IN (
    current_setting('finantrack.test_user_1')::uuid,
    current_setting('finantrack.test_user_2')::uuid
);

-- Simular autenticação do usuário 1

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

    v_category_id UUID;
    v_transaction_id UUID;
    v_count INTEGER;

BEGIN

    -- TESTE 1: Identidade autenticada

    IF auth.uid() IS DISTINCT FROM v_user_1 THEN
        RAISE EXCEPTION 'FALHA: identidade incorreta';
    END IF;

    RAISE NOTICE 'PASSOU: identidade autenticada';

    -- TESTE 2: Consultar perfil próprio

    SELECT COUNT(*) INTO v_count
    FROM public.profiles
    WHERE id = v_user_1;

    IF v_count <> 1 THEN
        RAISE EXCEPTION 'FALHA: perfil próprio';
    END IF;

    RAISE NOTICE 'PASSOU: consulta ao perfil próprio';

    -- TESTE 3: Bloquear perfil de terceiros

    SELECT COUNT(*) INTO v_count
    FROM public.profiles
    WHERE id = v_user_2;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'FALHA: perfil de terceiros';
    END IF;

    RAISE NOTICE 'PASSOU: bloqueio de perfil alheio';

    -- TESTE 4: Consultar categorias próprias

    SELECT COUNT(*) INTO v_count
    FROM public.categories
    WHERE user_id = v_user_1;

    IF v_count <> 18 THEN
        RAISE EXCEPTION 'FALHA: categorias próprias';
    END IF;

    RAISE NOTICE 'PASSOU: 18 categorias próprias';

    -- TESTE 5: Bloquear categorias de terceiros

    SELECT COUNT(*) INTO v_count
    FROM public.categories
    WHERE user_id = v_user_2;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'FALHA: categorias alheias';
    END IF;

    RAISE NOTICE 'PASSOU: bloqueio de categorias alheias';

    -- TESTE 6: Consultar transações próprias

    SELECT COUNT(*) INTO v_count
    FROM public.transactions
    WHERE user_id = v_user_1
    AND description = 'Transação temporária RLS';

    IF v_count < 1 THEN
        RAISE EXCEPTION 'FALHA: transações próprias';
    END IF;

    RAISE NOTICE 'PASSOU: consulta de transações próprias';

    -- TESTE 7: Bloquear consulta de transações alheias

    SELECT COUNT(*) INTO v_count
    FROM public.transactions
    WHERE user_id = v_user_2;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'FALHA: transações alheias';
    END IF;

    RAISE NOTICE 'PASSOU: bloqueio de transações alheias';

    -- TESTE 8: Inserir transação própria

    SELECT id INTO v_category_id
    FROM public.categories
    WHERE user_id = v_user_1
    AND name = 'Alimentação'
    AND type = 'expense';

    INSERT INTO public.transactions (
        user_id,
        category_id,
        description,
        amount,
        type
    )
    VALUES (
        v_user_1,
        v_category_id,
        'Teste de inserção',
        50.00,
        'expense'
    )
    RETURNING id INTO v_transaction_id;

    RAISE NOTICE 'PASSOU: inserção própria';

    -- TESTE 9: Bloquear inserção para outro usuário

    BEGIN

        INSERT INTO public.transactions (
            user_id,
            category_id,
            description,
            amount,
            type
        )
        VALUES (
            v_user_2,
            v_category_id,
            'Inserção não autorizada',
            50.00,
            'expense'
        );

        RAISE EXCEPTION 'FALHA: inserção não autorizada';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASSOU: bloqueio de inserção alheia';
    END;

    -- TESTE 10: Atualizar transação própria

    UPDATE public.transactions
    SET amount = 75.00
    WHERE id = v_transaction_id;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 1 THEN
        RAISE EXCEPTION 'FALHA: atualização própria';
    END IF;

    RAISE NOTICE 'PASSOU: atualização própria';

    -- TESTE 11: Bloquear atualização de terceiros

    UPDATE public.transactions
    SET amount = 999.00
    WHERE user_id = v_user_2;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'FALHA: atualização alheia';
    END IF;

    RAISE NOTICE 'PASSOU: bloqueio de atualização alheia';

    -- TESTE 12: Bloquear transferência de propriedade

    BEGIN

        UPDATE public.transactions
        SET user_id = v_user_2
        WHERE id = v_transaction_id;

        RAISE EXCEPTION 'FALHA: transferência de propriedade';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASSOU: bloqueio de transferência';
    END;

    -- TESTE 13: Bloquear exclusão de terceiros

    DELETE FROM public.transactions
    WHERE user_id = v_user_2;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'FALHA: exclusão alheia';
    END IF;

    RAISE NOTICE 'PASSOU: bloqueio de exclusão alheia';

    -- TESTE 14: Excluir transação própria

    DELETE FROM public.transactions
    WHERE id = v_transaction_id;

    GET DIAGNOSTICS v_count = ROW_COUNT;

    IF v_count <> 1 THEN
        RAISE EXCEPTION 'FALHA: exclusão própria';
    END IF;

    RAISE NOTICE 'PASSOU: exclusão própria';

    RAISE NOTICE '==================================';
    RAISE NOTICE '14 TESTES DE SEGURANÇA APROVADOS';
    RAISE NOTICE '==================================';

END;
$$;

RESET ROLE;

SELECT '14 testes de segurança aprovados' AS resultado;

-- Descartar todas as alterações realizadas nos testes

ROLLBACK;