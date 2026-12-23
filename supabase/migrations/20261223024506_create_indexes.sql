CREATE INDEX idx_game_sessions_status
ON public.game_sessions(status);

CREATE INDEX idx_game_players_player
ON public.game_players(player_id);

CREATE INDEX idx_game_players_session
ON public.game_players(game_session_id);

CREATE INDEX idx_card_instances_session_zone
ON public.card_instances(game_session_id, zone);

CREATE INDEX idx_card_instances_owner
ON public.card_instances(owner_player_id);

CREATE INDEX idx_game_actions_session
ON public.game_actions(game_session_id, created_at);

CREATE INDEX idx_game_actions_player
ON public.game_actions(player_id);

CREATE INDEX idx_game_mode_versions_mode
ON public.game_mode_versions(game_mode_id);