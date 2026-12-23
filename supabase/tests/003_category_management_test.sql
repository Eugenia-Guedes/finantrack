
BEGIN;

-- ==========================================
-- FINANTRACK - CATEGORY MANAGEMENT TESTS
-- ==========================================

-- ==========================================
-- 1. Preparação do ambiente
-- ==========================================

DO $$
DECLARE
    v_user1 UUID;
    v_user2 UUID;
    v_new_user UUID := gen_random_uuid();
    v_prefix TEXT;
    v_other_category UUID;
    v_default_category UUID;
    v_income_count INTEGER;
    v_expense_count INTEGER;
BEGIN
    SELECT id INTO v_user1
    FROM auth.users
    WHERE email = 'teste1@example.com';

    SELECT id INTO v_user2
    FROM auth.users
    WHERE email = 'teste2@example.com';

    IF v_user1 IS NULL OR v_user2 IS NULL THEN
        RAISE EXCEPTION
            'Os dois usuários de teste são obrigatórios.';
    END IF;

    v_prefix := 'Teste ' ||
        LEFT(gen_random_uuid()::TEXT, 8);

    -- Categoria personalizada do segundo usuário.
    INSERT INTO public.categories (
        user_id,
        name,
        type,
        icon,
        color
    )
    VALUES (
        v_user2,
        v_prefix || ' Outro usuário',
        'expense',
        'category',
        '#059669'
    )
    RETURNING id INTO v_other_category;

    SELECT id INTO v_default_category
    FROM public.categories
    WHERE user_id = v_user1
        AND is_default = TRUE
    LIMIT 1;

    IF v_default_category IS NULL THEN
        RAISE EXCEPTION
            'Categoria padrão não encontrada.';
    END IF;

    PERFORM set_config(
        'finantrack.test_user1',
        v_user1::TEXT,
        TRUE
    );

    PERFORM set_config(
        'finantrack.test_user2',
        v_user2::TEXT,
        TRUE
    );

    PERFORM set_config(
        'finantrack.test_prefix',
        v_prefix,
        TRUE
    );

    PERFORM set_config(
        'finantrack.other_category',
        v_other_category::TEXT,
        TRUE
    );

    PERFORM set_config(
        'finantrack.default_category',
        v_default_category::TEXT,
        TRUE
    );

    -- Verificar criação automática de categorias
    -- para um novo usuário temporário.

    INSERT INTO auth.users (
        id,
        email,
        raw_user_meta_data,
        created_at,
        updated_at
    )
    VALUES (
        v_new_user,
        v_new_user::TEXT || '@example.com',
        '{"full_name":"Teste temporário"}'::JSONB,
        NOW(),
        NOW()
    );

    SELECT
        COUNT(*) FILTER (
            WHERE type = 'income'
        ),
        COUNT(*) FILTER (
            WHERE type = 'expense'
        )
    INTO
        v_income_count,
        v_expense_count
    FROM public.categories
    WHERE user_id = v_new_user
        AND is_default = TRUE;

    IF v_income_count <> 6
        OR v_expense_count <> 12 THEN

        RAISE EXCEPTION
            'Teste 27 falhou: categorias padrão incorretas.';
    END IF;

    RAISE NOTICE
        'PASS 27 - Criação automática das 18 categorias padrão';

END;
$$;

-- ==========================================
-- 2. Simular usuário autenticado
-- ==========================================

SET LOCAL ROLE authenticated;

SELECT set_config(
    'request.jwt.claim.sub',
    current_setting('finantrack.test_user1'),
    TRUE
);

-- ==========================================
-- 3. Testes de gerenciamento e segurança
-- ==========================================

DO $$
DECLARE
    v_user1 UUID :=
        current_setting('finantrack.test_user1')::UUID;

    v_user2 UUID :=
        current_setting('finantrack.test_user2')::UUID;

    v_prefix TEXT :=
        current_setting('finantrack.test_prefix');

    v_other_category UUID :=
        current_setting('finantrack.other_category')::UUID;

    v_default_category UUID :=
        current_setting('finantrack.default_category')::UUID;

    v_category UUID;
    v_income_category UUID;
    v_transaction UUID;
    v_budget UUID;
    v_recurring UUID;

    v_count INTEGER;
    v_rows INTEGER;
    v_name TEXT;
    v_icon TEXT;
    v_color TEXT;
    v_is_default BOOLEAN;

BEGIN

    -- ======================================
    -- TESTE 01 - Identidade autenticada
    -- ======================================

    IF auth.uid() IS DISTINCT FROM v_user1 THEN
        RAISE EXCEPTION 'Teste 01 falhou.';
    END IF;

    RAISE NOTICE 'PASS 01 - Identidade autenticada';

    -- ======================================
    -- TESTE 02 - Consultar categorias próprias
    -- ======================================

    SELECT COUNT(*) INTO v_count
    FROM public.categories
    WHERE user_id = v_user1;

    IF v_count < 18 THEN
        RAISE EXCEPTION 'Teste 02 falhou.';
    END IF;

    RAISE NOTICE 'PASS 02 - Consulta de categorias próprias';

    -- ======================================
    -- TESTE 03 - Isolamento de categorias
    -- ======================================

    SELECT COUNT(*) INTO v_count
    FROM public.categories
    WHERE user_id = v_user2;

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'Teste 03 falhou.';
    END IF;

    RAISE NOTICE 'PASS 03 - Isolamento entre usuários';

    -- ======================================
    -- TESTE 04 - Cadastro personalizado
    -- ======================================

    INSERT INTO public.categories (
        user_id,
        name,
        type,
        icon,
        color
    )
    VALUES (
        v_user1,
        v_prefix || ' Academia',
        'expense',
        'fitness_center',
        '#8B5CF6'
    )
    RETURNING id, is_default
    INTO v_category, v_is_default;

    IF v_category IS NULL
        OR v_is_default IS DISTINCT FROM FALSE THEN
        RAISE EXCEPTION 'Teste 04 falhou.';
    END IF;

    RAISE NOTICE 'PASS 04 - Cadastro personalizado';

    -- ======================================
    -- TESTE 05 - Edição permitida
    -- ======================================

    UPDATE public.categories
    SET
        name = v_prefix || ' Esportes',
        icon = 'sports_soccer',
        color = '#3B82F6'
    WHERE id = v_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    SELECT name, icon, color
    INTO v_name, v_icon, v_color
    FROM public.categories
    WHERE id = v_category;

    IF v_rows <> 1
        OR v_name IS DISTINCT FROM
            (v_prefix || ' Esportes')
        OR v_icon IS DISTINCT FROM 'sports_soccer'
        OR v_color IS DISTINCT FROM '#3B82F6' THEN

        RAISE EXCEPTION 'Teste 05 falhou.';
    END IF;

    RAISE NOTICE 'PASS 05 - Edição permitida';

    -- ======================================
    -- TESTE 06 - Nome duplicado
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user1,
            v_prefix || ' Esportes',
            'expense'
        );

        RAISE EXCEPTION 'Teste 06 falhou.';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 06 - Nome duplicado bloqueado';
    END;

    -- ======================================
    -- TESTE 07 - Duplicidade normalizada
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user1,
            UPPER(v_prefix || ' Esportes'),
            'expense'
        );

        RAISE EXCEPTION 'Teste 07 falhou.';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 07 - Duplicidade normalizada bloqueada';
    END;

    -- ======================================
    -- TESTE 08 - Mesmo nome em tipos distintos
    -- ======================================

    INSERT INTO public.categories (
        user_id, name, type
    )
    VALUES (
        v_user1,
        v_prefix || ' Esportes',
        'income'
    )
    RETURNING id INTO v_income_category;

    IF v_income_category IS NULL THEN
        RAISE EXCEPTION 'Teste 08 falhou.';
    END IF;

    RAISE NOTICE 'PASS 08 - Mesmo nome em tipos diferentes';

    -- ======================================
    -- TESTE 09 - Nome vazio
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user1, '', 'expense'
        );

        RAISE EXCEPTION 'Teste 09 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 09 - Nome vazio bloqueado';
    END;

    -- ======================================
    -- TESTE 10 - Nome muito longo
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user1,
            REPEAT('A', 51),
            'expense'
        );

        RAISE EXCEPTION 'Teste 10 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 10 - Nome longo bloqueado';
    END;

    -- ======================================
    -- TESTE 11 - Espaços externos
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user1,
            '  ' || v_prefix || ' Espaços  ',
            'expense'
        );

        RAISE EXCEPTION 'Teste 11 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 11 - Espaços externos bloqueados';
    END;

    -- ======================================
    -- TESTE 12 - Cor inválida
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type, color
        )
        VALUES (
            v_user1,
            v_prefix || ' Cor',
            'expense',
            'red'
        );

        RAISE EXCEPTION 'Teste 12 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 12 - Cor inválida bloqueada';
    END;

    -- ======================================
    -- TESTE 13 - Ícone inválido
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type, icon
        )
        VALUES (
            v_user1,
            v_prefix || ' Ícone',
            'expense',
            'Shopping Cart'
        );

        RAISE EXCEPTION 'Teste 13 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 13 - Ícone inválido bloqueado';
    END;

    -- ======================================
    -- TESTE 14 - Ícone muito longo
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type, icon
        )
        VALUES (
            v_user1,
            v_prefix || ' Ícone longo',
            'expense',
            REPEAT('a', 51)
        );

        RAISE EXCEPTION 'Teste 14 falhou.';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 14 - Ícone longo bloqueado';
    END;

    -- ======================================
    -- TESTE 15 - Alteração do tipo
    -- ======================================

    BEGIN
        UPDATE public.categories
        SET type = 'income'
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 15 falhou.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS 15 - Alteração do tipo bloqueada';
    END;

    -- ======================================
    -- TESTE 16 - Alteração do proprietário
    -- ======================================

    BEGIN
        UPDATE public.categories
        SET user_id = v_user2
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 16 falhou.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS 16 - Alteração do proprietário bloqueada';
    END;

    -- ======================================
    -- TESTE 17 - Alteração de is_default
    -- ======================================

    BEGIN
        UPDATE public.categories
        SET is_default = TRUE
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 17 falhou.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS 17 - Alteração de is_default bloqueada';
    END;

    -- ======================================
    -- TESTE 18 - Criar categoria padrão
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id,
            name,
            type,
            is_default
        )
        VALUES (
            v_user1,
            v_prefix || ' Padrão',
            'expense',
            TRUE
        );

        RAISE EXCEPTION 'Teste 18 falhou.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS 18 - Cadastro de categoria padrão bloqueado';
    END;

    -- ======================================
    -- TESTE 19 - Excluir categoria padrão
    -- ======================================

    DELETE FROM public.categories
    WHERE id = v_default_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows <> 0 THEN
        RAISE EXCEPTION 'Teste 19 falhou.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.categories
        WHERE id = v_default_category
            AND is_default = TRUE
    ) THEN
        RAISE EXCEPTION
            'Teste 19 falhou: categoria não preservada.';
    END IF;

    RAISE NOTICE 'PASS 19 - Exclusão de categoria padrão bloqueada';

    -- ======================================
    -- TESTE 20 - Cadastro para outro usuário
    -- ======================================

    BEGIN
        INSERT INTO public.categories (
            user_id, name, type
        )
        VALUES (
            v_user2,
            v_prefix || ' Indevida',
            'expense'
        );

        RAISE EXCEPTION 'Teste 20 falhou.';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS 20 - Cadastro para terceiros bloqueado';
    END;

    -- ======================================
    -- TESTE 21 - Edição de terceiros
    -- ======================================

    UPDATE public.categories
    SET name = v_prefix || ' Alterada'
    WHERE id = v_other_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows <> 0 THEN
        RAISE EXCEPTION 'Teste 21 falhou.';
    END IF;

    RAISE NOTICE 'PASS 21 - Edição de terceiros bloqueada';

    -- ======================================
    -- TESTE 22 - Exclusão de terceiros
    -- ======================================

    DELETE FROM public.categories
    WHERE id = v_other_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows <> 0 THEN
        RAISE EXCEPTION 'Teste 22 falhou.';
    END IF;

    RAISE NOTICE 'PASS 22 - Exclusão de terceiros bloqueada';

    -- ======================================
    -- TESTE 23 - Vínculo com transação
    -- ======================================

    INSERT INTO public.transactions (
        user_id,
        category_id,
        description,
        amount,
        type,
        transaction_date
    )
    VALUES (
        v_user1,
        v_category,
        'Teste de vínculo',
        100.00,
        'expense',
        CURRENT_DATE
    )
    RETURNING id INTO v_transaction;

    BEGIN
        DELETE FROM public.categories
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 23 falhou.';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 23 - Vínculo com transação protegido';
    END;

    DELETE FROM public.transactions
    WHERE id = v_transaction;

    -- ======================================
    -- TESTE 24 - Vínculo com orçamento
    -- ======================================

    INSERT INTO public.budgets (
        user_id,
        category_id,
        amount,
        month,
        year
    )
    VALUES (
        v_user1,
        v_category,
        500.00,
        6,
        2099
    )
    RETURNING id INTO v_budget;

    BEGIN
        DELETE FROM public.categories
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 24 falhou.';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 24 - Vínculo com orçamento protegido';
    END;

    DELETE FROM public.budgets
    WHERE id = v_budget;

    -- ======================================
    -- TESTE 25 - Vínculo com recorrência
    -- ======================================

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
    VALUES (
        v_user1,
        v_category,
        'Teste de recorrência',
        100.00,
        'expense',
        'monthly',
        CURRENT_DATE,
        CURRENT_DATE
    )
    RETURNING id INTO v_recurring;

    BEGIN
        DELETE FROM public.categories
        WHERE id = v_category;

        RAISE EXCEPTION 'Teste 25 falhou.';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 25 - Vínculo com recorrência protegido';
    END;

    DELETE FROM public.recurring_transactions
    WHERE id = v_recurring;

    -- ======================================
    -- TESTE 26 - Exclusão sem vínculos
    -- ======================================

    DELETE FROM public.categories
    WHERE id = v_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows <> 1 THEN
        RAISE EXCEPTION 'Teste 26 falhou.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.categories
        WHERE id = v_category
    ) THEN
        RAISE EXCEPTION
            'Teste 26 falhou: categoria ainda existe.';
    END IF;

    DELETE FROM public.categories
    WHERE id = v_income_category;

    GET DIAGNOSTICS v_rows = ROW_COUNT;

    IF v_rows <> 1 THEN
        RAISE EXCEPTION
            'Teste 26 falhou: categoria de receita.';
    END IF;

    RAISE NOTICE 'PASS 26 - Exclusão sem vínculos';

END;
$$;

-- ==========================================
-- 4. Resultado final
-- ==========================================

RESET ROLE;

SELECT
    '27/27 testes SQL de categorias aprovados'
    AS resultado;

-- Nenhum registro temporário será persistido.

ROLLBACK;
