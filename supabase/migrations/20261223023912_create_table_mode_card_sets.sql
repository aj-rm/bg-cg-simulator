CREATE TABLE public.mode_card_sets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_mode_version_id UUID NOT NULL
        REFERENCES public.game_mode_versions(id),

    card_definition_id UUID NOT NULL
        REFERENCES public.card_definitions(id),

    copies INTEGER NOT NULL DEFAULT 1,

    UNIQUE(game_mode_version_id, card_definition_id),

    CHECK (copies > 0)
);