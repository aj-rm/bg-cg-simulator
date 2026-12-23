-- =========================================
-- ADMINISTRATORS
-- =========================================

CREATE TABLE public.app_admins (
    user_id UUID PRIMARY KEY
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.app_admins ENABLE ROW LEVEL SECURITY;

-- Ningún usuario normal tendrá acceso directo
-- a esta tabla mediante la API.
REVOKE ALL ON public.app_admins
FROM PUBLIC, anon, authenticated;
