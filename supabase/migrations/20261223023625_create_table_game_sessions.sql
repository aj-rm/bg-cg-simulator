CREATE TABLE public.game_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_mode_version_id UUID NOT NULL
        REFERENCES public.game_mode_versions(id),

    room_code TEXT NOT NULL UNIQUE,

    host_player_id UUID,

    status TEXT NOT NULL DEFAULT 'waiting'
        CHECK (status IN (
            'waiting',
            'active',
            'finished',
            'cancelled'
        )),

    current_turn_player_id UUID,

    turn_number INTEGER NOT NULL DEFAULT 0,

    state_version BIGINT NOT NULL DEFAULT 0,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    started_at TIMESTAMPTZ,
    finished_at TIMESTAMPTZ,

    CHECK (turn_number >= 0),
    CHECK (state_version >= 0)
);