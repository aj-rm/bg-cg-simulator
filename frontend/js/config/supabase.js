
import { createClient } from
    "https://esm.sh/@supabase/supabase-js@2";

const SUPABASE_URL = "https://ohyiyoattwqoscizvzky.supabase.co";

const SUPABASE_KEY = "sb_publishable_xGw6PUN-H6I_rprsonW4Vw_8fJxl_0y";

export const supabase = createClient(
    SUPABASE_URL,
    SUPABASE_KEY
);
