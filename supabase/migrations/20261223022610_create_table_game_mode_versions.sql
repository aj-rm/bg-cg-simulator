CREATE TABLE public.game_mode_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_mode_id UUID NOT NULL
        REFERENCES public.game_modes(id),

    version INTEGER NOT NULL,

    min_players SMALLINT NOT NULL DEFAULT 2,
    max_players SMALLINT NOT NULL DEFAULT 8,

    -- Configuración específica de reglas
    rules_config JSONB NOT NULL DEFAULT '{}',

    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE(game_mode_id, version),

    CHECK (min_players >= 1),
    CHECK (max_players >= min_players)
);