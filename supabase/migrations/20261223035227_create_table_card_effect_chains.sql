
CREATE TABLE public.card_effect_chains (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    card_definition_id UUID NOT NULL
        REFERENCES public.card_definitions(id)
        ON DELETE CASCADE,

    chain_key TEXT NOT NULL,

    description TEXT,

    -- Configuración general de la cadena
    execution_mode TEXT NOT NULL DEFAULT 'sequential'
        CHECK (execution_mode IN (
            'sequential',
            'parallel'
        )),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (card_definition_id, chain_key)
);
