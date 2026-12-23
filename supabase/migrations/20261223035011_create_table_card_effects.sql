
CREATE TABLE public.card_effects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    card_definition_id UUID NOT NULL
        REFERENCES public.card_definitions(id)
        ON DELETE CASCADE,

    -- Identificador que reconocerá el motor del juego
    effect_key TEXT NOT NULL,

    -- Cuándo se activa el efecto
    trigger_type TEXT NOT NULL DEFAULT 'on_play'
        CHECK (trigger_type IN (
            'on_play',
            'on_draw',
            'on_discard',
            'passive',
            'on_turn_start',
            'on_turn_end'
        )),

    -- Orden de ejecución si hay varios efectos
    execution_order INTEGER NOT NULL DEFAULT 0,

    -- Configuración específica del efecto
    config JSONB NOT NULL DEFAULT '{}'::JSONB,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_card_effects_definition
ON public.card_effects(card_definition_id);
