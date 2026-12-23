CREATE TABLE public.card_definitions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    card_game_id UUID NOT NULL
        REFERENCES public.card_games(id),

    code TEXT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,

    image_url TEXT,

    card_type TEXT,

    -- Propiedades específicas de la carta
    properties JSONB NOT NULL DEFAULT '{}',

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE(card_game_id, code),
    UNIQUE(id, card_game_id)
);