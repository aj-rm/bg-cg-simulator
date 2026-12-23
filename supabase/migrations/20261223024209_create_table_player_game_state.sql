CREATE TABLE public.player_game_state (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_session_id UUID NOT NULL,

    game_player_id UUID NOT NULL,

    state JSONB NOT NULL DEFAULT '{}',

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE(game_session_id, game_player_id),

    FOREIGN KEY (game_player_id, game_session_id)
        REFERENCES public.game_players(id, game_session_id)
        ON DELETE CASCADE
);