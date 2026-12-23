-- =========================================
-- PUBLIC CATALOG
-- =========================================

CREATE POLICY "Read published games"
ON public.card_games
FOR SELECT
TO authenticated
USING (is_published = TRUE);

CREATE POLICY "Read published modes"
ON public.game_modes
FOR SELECT
TO authenticated
USING (is_published = TRUE);

CREATE POLICY "Read published versions"
ON public.game_mode_versions
FOR SELECT
TO authenticated
USING (
    is_published = TRUE
);

CREATE POLICY "Read card definitions"
ON public.card_definitions
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.card_games g
        WHERE g.id = card_definitions.card_game_id
        AND g.is_published = TRUE
    )
);

CREATE POLICY "Read published card sets"
ON public.mode_card_sets
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_mode_versions v
        JOIN public.game_modes m
            ON m.id = v.game_mode_id
        JOIN public.card_games g
            ON g.id = m.card_game_id
        WHERE v.id = mode_card_sets.game_mode_version_id
        AND v.is_published = TRUE
        AND m.is_published = TRUE
        AND g.is_published = TRUE
    )
);

-- =========================================
-- PROFILES
-- =========================================

CREATE POLICY "Read player profiles"
ON public.profiles
FOR SELECT
TO authenticated
USING (TRUE);

CREATE POLICY "Update own profile"
ON public.profiles
FOR UPDATE
TO authenticated
USING (id = (SELECT auth.uid()))
WITH CHECK (id = (SELECT auth.uid()));

-- =========================================
-- GAME SESSIONS
-- =========================================

CREATE POLICY "Read sessions as participant"
ON public.game_sessions
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players p
        WHERE p.game_session_id = game_sessions.id
        AND p.player_id = (SELECT auth.uid())
    )
);

-- =========================================
-- GAME PLAYERS
-- =========================================

CREATE POLICY "Read players in own games"
ON public.game_players
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players me
        WHERE me.game_session_id =
            game_players.game_session_id
        AND me.player_id = (SELECT auth.uid())
    )
);

-- =========================================
-- PUBLIC GAME STATE
-- =========================================

CREATE POLICY "Read public game state"
ON public.game_public_state
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players p
        WHERE p.game_session_id =
            game_public_state.game_session_id
        AND p.player_id = (SELECT auth.uid())
    )
);

-- =========================================
-- PRIVATE PLAYER STATE
-- =========================================

CREATE POLICY "Read own private state"
ON public.player_game_state
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players p
        WHERE p.id = player_game_state.game_player_id
        AND p.player_id = (SELECT auth.uid())
        AND p.game_session_id =
            player_game_state.game_session_id
    )
);

-- =========================================
-- CARD INSTANCES
-- =========================================

CREATE POLICY "Read authorized cards"
ON public.card_instances
FOR SELECT
TO authenticated
USING (
    (
        zone IN ('table', 'discard', 'exile')
        AND EXISTS (
            SELECT 1
            FROM public.game_players p
            WHERE p.game_session_id =
                card_instances.game_session_id
            AND p.player_id = (SELECT auth.uid())
        )
    )
    OR
    (
        owner_player_id IS NOT NULL
        AND EXISTS (
            SELECT 1
            FROM public.game_players p
            WHERE p.id = card_instances.owner_player_id
            AND p.player_id = (SELECT auth.uid())
        )
    )
);

-- =========================================
-- GAME ACTIONS
-- =========================================

CREATE POLICY "Read authorized game actions"
ON public.game_actions
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players p
        WHERE p.game_session_id =
            game_actions.game_session_id
        AND p.player_id = (SELECT auth.uid())
    )
    AND
    (
        visible_to_player_id IS NULL
        OR visible_to_player_id = (SELECT auth.uid())
    )
);