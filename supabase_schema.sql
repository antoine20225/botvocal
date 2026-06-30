-- ============================================
-- SCHEMA SUPABASE - Discord Bots
-- ============================================

-- Table config générale
CREATE TABLE IF NOT EXISTS config (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table bibliothèque audio
CREATE TABLE IF NOT EXISTS bibliotheque_audio (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom TEXT NOT NULL UNIQUE,
  chemin_fichier TEXT NOT NULL,
  duree INTEGER,
  date_ajout TIMESTAMPTZ DEFAULT NOW()
);

-- Table sonneries programmées
CREATE TABLE IF NOT EXISTS sonneries (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom TEXT,
  heure TIME NOT NULL,
  fichier TEXT NOT NULL,
  jours_actifs TEXT[] DEFAULT ARRAY['lundi','mardi','mercredi','jeudi','vendredi','samedi','dimanche'],
  volume INTEGER DEFAULT 100 CHECK (volume >= 0 AND volume <= 100),
  actif BOOLEAN DEFAULT TRUE,
  fade_in BOOLEAN DEFAULT TRUE,
  fade_out BOOLEAN DEFAULT TRUE,
  verrou_apres BOOLEAN DEFAULT TRUE,
  date_debut DATE,
  date_fin DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table annonces
CREATE TABLE IF NOT EXISTS annonces (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  date_heure TIMESTAMPTZ NOT NULL,
  type TEXT CHECK (type IN ('audio', 'tts')) DEFAULT 'audio',
  contenu TEXT NOT NULL,
  langue TEXT DEFAULT 'fr',
  statut TEXT CHECK (statut IN ('en_attente', 'en_cours', 'termine', 'annule')) DEFAULT 'en_attente',
  salons_cibles TEXT[],
  created_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table verrous salon (coordination entre bots)
CREATE TABLE IF NOT EXISTS salon_locks (
  salon_id TEXT PRIMARY KEY,
  bot_id INTEGER NOT NULL,
  locked_at TIMESTAMPTZ DEFAULT NOW(),
  type_action TEXT DEFAULT 'sonnerie'
);

-- Table heartbeat bots
CREATE TABLE IF NOT EXISTS bot_heartbeat (
  bot_id INTEGER PRIMARY KEY,
  bot_name TEXT,
  derniere_vie TIMESTAMPTZ DEFAULT NOW(),
  statut TEXT DEFAULT 'online',
  salon_actuel TEXT
);

-- Table logs
CREATE TABLE IF NOT EXISTS logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  bot_id INTEGER,
  action TEXT NOT NULL,
  salon_id TEXT,
  salon_nom TEXT,
  details TEXT,
  niveau TEXT DEFAULT 'info' CHECK (niveau IN ('info', 'warn', 'error')),
  timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Table jours silence (pas de sonnerie)
CREATE TABLE IF NOT EXISTS jours_silence (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  date_silence DATE NOT NULL UNIQUE,
  raison TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Table verrouillages catégorie
CREATE TABLE IF NOT EXISTS verrouillages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  date_verrouillage DATE NOT NULL,
  annule BOOLEAN DEFAULT FALSE,
  annule_at TIMESTAMPTZ,
  sonnerie_id UUID REFERENCES sonneries(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- DONNÉES PAR DÉFAUT
-- ============================================

INSERT INTO config (key, value) VALUES
  ('timezone', 'Europe/Paris'),
  ('guild_id', '1492463423542399066'),
  ('categorie_id', '1519474984047607810'),
  ('salon_logs_id', ''),
  ('vip_role_id', ''),
  ('verrou_delai_minutes', '5'),
  ('bot_count', '4'),
  ('heartbeat_interval', '30'),
  ('cooldown_entre_bots', '10')
ON CONFLICT (key) DO NOTHING;

-- ============================================
-- INDEX POUR PERFORMANCES
-- ============================================

CREATE INDEX IF NOT EXISTS idx_sonneries_heure ON sonneries(heure) WHERE actif = TRUE;
CREATE INDEX IF NOT EXISTS idx_annonces_date ON annonces(date_heure) WHERE statut = 'en_attente';
CREATE INDEX IF NOT EXISTS idx_logs_timestamp ON logs(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_logs_bot_id ON logs(bot_id);

-- ============================================
-- REALTIME (activer pour synchronisation)
-- ============================================

ALTER PUBLICATION supabase_realtime ADD TABLE salon_locks;
ALTER PUBLICATION supabase_realtime ADD TABLE bot_heartbeat;
ALTER PUBLICATION supabase_realtime ADD TABLE annonces;
ALTER PUBLICATION supabase_realtime ADD TABLE sonneries;
