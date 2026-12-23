CREATE TABLE public.game_actions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_session_id UUID NOT NULL
        REFERENCES public.game_sessions(id)
        ON DELETE CASCADE,

    player_id UUID NOT NULL
        REFERENCES public.profiles(id),

    action_type TEXT NOT NULL,

    payload JSONB NOT NULL DEFAULT '{}',

    -- NULL: acción pública.
    -- UUID: acción visible únicamente para ese jugador.
    visible_to_player_id UUID
        REFERENCES public.profiles(id),

    turn_number INTEGER NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);