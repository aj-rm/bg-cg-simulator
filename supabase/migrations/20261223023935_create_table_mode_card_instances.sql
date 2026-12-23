CREATE TABLE public.card_instances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_session_id UUID NOT NULL
        REFERENCES public.game_sessions(id)
        ON DELETE CASCADE,

    card_definition_id UUID NOT NULL
        REFERENCES public.card_definitions(id),

    owner_player_id UUID,

    zone TEXT NOT NULL DEFAULT 'deck'
        CHECK (zone IN (
            'deck',
            'hand',
            'table',
            'discard',
            'exile'
        )),

    position INTEGER NOT NULL DEFAULT 0,

    -- Estado individual de la carta
    state JSONB NOT NULL DEFAULT '{}',

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (owner_player_id, game_session_id)
        REFERENCES public.game_players(id, game_session_id),

    CHECK (
        (zone = 'hand' AND owner_player_id IS NOT NULL)
        OR zone <> 'hand'
    )
);