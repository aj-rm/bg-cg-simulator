-- =========================================
-- ENABLE RLS
-- =========================================

ALTER TABLE public.card_games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_modes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_mode_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.game_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_players ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.card_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mode_card_sets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.card_instances ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.game_public_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.player_game_state ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.game_actions ENABLE ROW LEVEL SECURITY;