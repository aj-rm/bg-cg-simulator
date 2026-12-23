ALTER TABLE public.card_effects

ADD COLUMN chain_id UUID
REFERENCES public.card_effect_chains(id)

ON DELETE CASCADE;



ALTER TABLE public.game_effects

ADD COLUMN chain_id UUID
REFERENCES public.card_effect_chains(id),

ADD COLUMN parent_effect_id UUID
REFERENCES public.game_effects(id),

ADD COLUMN execution_order INTEGER NOT NULL DEFAULT 0,

ADD COLUMN depth INTEGER NOT NULL DEFAULT 0;
