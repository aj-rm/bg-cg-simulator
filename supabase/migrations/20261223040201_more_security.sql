-- =========================================
-- CARD EFFECT CHAINS
-- =========================================

CREATE POLICY "Read published card effect chains"
ON public.card_effect_chains
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.card_definitions cd
        JOIN public.card_games g
            ON g.id = cd.card_game_id
        WHERE cd.id = card_effect_chains.card_definition_id
        AND g.is_published = TRUE
    )
);


-- =========================================
-- CARD EFFECTS
-- =========================================

CREATE POLICY "Read published card effects"
ON public.card_effects
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.card_definitions cd
        JOIN public.card_games g
            ON g.id = cd.card_game_id
        WHERE cd.id = card_effects.card_definition_id
        AND g.is_published = TRUE
    )
);


-- =========================================
-- GAME EFFECTS
-- =========================================

CREATE POLICY "Read authorized game effects"
ON public.game_effects
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.game_players p
        WHERE p.game_session_id =
            game_effects.game_session_id
        AND p.player_id = (SELECT auth.uid())
    )
    AND (
        game_effects.visible_to_player_id IS NULL
        OR game_effects.visible_to_player_id =
            (SELECT auth.uid())
    )
);