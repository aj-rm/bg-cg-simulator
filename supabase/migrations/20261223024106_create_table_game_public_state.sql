CREATE TABLE public.game_public_state (
    game_session_id UUID PRIMARY KEY
        REFERENCES public.game_sessions(id)
        ON DELETE CASCADE,

    state JSONB NOT NULL DEFAULT '{}',

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);