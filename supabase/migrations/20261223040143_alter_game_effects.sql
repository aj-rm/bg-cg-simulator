ALTER TABLE public.game_effects
ADD COLUMN visible_to_player_id UUID
REFERENCES public.profiles(id);