CREATE OR REPLACE FUNCTION public.is_app_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.app_admins
        WHERE user_id = (SELECT auth.uid())
    );
$$;

REVOKE ALL ON FUNCTION public.is_app_admin()
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.is_app_admin()
TO authenticated;



-- Quitar permisos previos
REVOKE ALL ON ALL TABLES IN SCHEMA public
FROM anon, authenticated;

-- Lectura para usuarios autenticados
GRANT SELECT ON ALL TABLES IN SCHEMA public
TO authenticated;

-- Permitir operaciones de escritura a nivel de tabla.
-- RLS determinará quién puede realizarlas.
GRANT INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public
TO authenticated;



DO $$
DECLARE
    tbl TEXT;
    tables TEXT[] := ARRAY[
        'card_games',
        'game_modes',
        'game_mode_versions',
        'profiles',
        'game_sessions',
        'game_players',
        'card_definitions',
        'mode_card_sets',
        'card_instances',
        'game_public_state',
        'player_game_state',
        'game_actions',
        'card_effects',
        'card_effect_chains',
        'game_effects'
    ];
BEGIN
    FOREACH tbl IN ARRAY tables LOOP

        EXECUTE format(
            'CREATE POLICY %I ON public.%I
             FOR SELECT TO authenticated
             USING (public.is_app_admin())',
            'Admin read all ' || tbl,
            tbl
        );

        EXECUTE format(
            'CREATE POLICY %I ON public.%I
             FOR INSERT TO authenticated
             WITH CHECK (public.is_app_admin())',
            'Admin insert ' || tbl,
            tbl
        );

        EXECUTE format(
            'CREATE POLICY %I ON public.%I
             FOR UPDATE TO authenticated
             USING (public.is_app_admin())
             WITH CHECK (public.is_app_admin())',
            'Admin update ' || tbl,
            tbl
        );

        EXECUTE format(
            'CREATE POLICY %I ON public.%I
             FOR DELETE TO authenticated
             USING (public.is_app_admin())',
            'Admin delete ' || tbl,
            tbl
        );

    END LOOP;
END $$;