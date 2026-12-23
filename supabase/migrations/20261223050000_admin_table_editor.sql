CREATE POLICY "Admin read app admins" ON public.app_admins
FOR SELECT TO authenticated USING (public.is_app_admin());

CREATE POLICY "Admin insert app admins" ON public.app_admins
FOR INSERT TO authenticated WITH CHECK (public.is_app_admin());

CREATE POLICY "Admin update app admins" ON public.app_admins
FOR UPDATE TO authenticated USING (public.is_app_admin())
WITH CHECK (public.is_app_admin());

CREATE POLICY "Admin delete app admins" ON public.app_admins
FOR DELETE TO authenticated USING (public.is_app_admin());

GRANT SELECT, INSERT, UPDATE, DELETE ON public.app_admins TO authenticated;

CREATE OR REPLACE FUNCTION public.is_game_participant(session_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.game_players
        WHERE game_session_id = session_id AND player_id = (SELECT auth.uid())
    );
$$;

REVOKE ALL ON FUNCTION public.is_game_participant(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_game_participant(uuid) TO authenticated;

DROP POLICY "Read players in own games" ON public.game_players;
CREATE POLICY "Read players in own games" ON public.game_players
FOR SELECT TO authenticated USING (public.is_game_participant(game_session_id));

CREATE OR REPLACE FUNCTION public.admin_table_schema()
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    result jsonb;
BEGIN
    IF NOT public.is_app_admin() THEN
        RAISE EXCEPTION 'Administrator access required' USING ERRCODE = '42501';
    END IF;

    SELECT jsonb_object_agg(table_name, columns)
    INTO result
    FROM (
        SELECT c.relname AS table_name,
            jsonb_agg(jsonb_build_object(
                'name', a.attname,
                'type', pg_catalog.format_type(a.atttypid, a.atttypmod),
                'nullable', NOT a.attnotnull,
                'has_default', a.atthasdef OR a.attidentity <> '',
                'primary_key', EXISTS (
                    SELECT 1 FROM pg_catalog.pg_index i
                    WHERE i.indrelid = c.oid AND i.indisprimary AND a.attnum = ANY(i.indkey)
                )
            ) ORDER BY a.attnum) AS columns
        FROM pg_catalog.pg_class c
        JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
        JOIN pg_catalog.pg_attribute a ON a.attrelid = c.oid
        WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')
          AND c.relname = ANY (ARRAY[
              'card_games', 'game_modes', 'game_mode_versions', 'profiles',
              'game_sessions', 'game_players', 'card_definitions', 'mode_card_sets',
              'card_instances', 'game_public_state', 'player_game_state', 'game_actions',
              'card_effects', 'card_effect_chains', 'game_effects', 'app_admins'
          ])
          AND a.attnum > 0 AND NOT a.attisdropped
        GROUP BY c.relname
    ) tables;

    RETURN COALESCE(result, '{}'::jsonb);
END;
$$;

REVOKE ALL ON FUNCTION public.admin_table_schema() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_table_schema() TO authenticated;