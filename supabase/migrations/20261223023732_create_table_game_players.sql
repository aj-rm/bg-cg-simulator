CREATE TABLE public.game_players (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    game_session_id UUID NOT NULL
        REFERENCES public.game_sessions(id)
        ON DELETE CASCADE,

    player_id UUID NOT NULL
        REFERENCES public.profiles(id),

    seat_order SMALLINT NOT NULL,

    status TEXT NOT NULL DEFAULT 'active'
        CHECK (status IN (
            'active',
            'disconnected',
            'left',
            'eliminated'
        )),

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE(game_session_id, player_id),
    UNIQUE(game_session_id, seat_order),
    UNIQUE(id, game_session_id)
);

ALTER TABLE public.game_sessions
ADD CONSTRAINT fk_game_session_host
FOREIGN KEY (host_player_id)
REFERENCES public.game_players(id);

ALTER TABLE public.game_sessions
ADD CONSTRAINT fk_game_session_current_player
FOREIGN KEY (current_turn_player_id)
REFERENCES public.game_players(id);