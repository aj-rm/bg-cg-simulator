CREATE TABLE public.game_modes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    card_game_id UUID NOT NULL
        REFERENCES public.card_games(id),

    code TEXT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,

    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE(card_game_id, code),
    UNIQUE(id, card_game_id)
);