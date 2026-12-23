
CREATE TABLE public.game_effects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_session_id UUID NOT NULL
        REFERENCES public.game_sessions(id)
        ON DELETE CASCADE,

    card_effect_id UUID NOT NULL
        REFERENCES public.card_effects(id),

    source_card_instance_id UUID
        REFERENCES public.card_instances(id),

    source_player_id UUID,
    target_player_id UUID,

    -- pending: esperando una decisión
    -- resolving: en proceso
    -- resolved: completado
    -- cancelled: cancelado
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN (
            'pending',
            'resolving',
            'resolved',
            'cancelled'
        )),

    -- Información adicional para resolver el efecto
    context JSONB NOT NULL DEFAULT '{}'::JSONB,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ
);

CREATE INDEX idx_game_effects_session_status
ON public.game_effects(game_session_id, status);
