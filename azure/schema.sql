-- LegalSense MCP 0.7.0: cache-tabel voor Azure Database for PostgreSQL (Flexible Server).
-- Draai dit als beheerder. Daarna draait de app als rol "legalsense_app",
-- en zet je LEGALSENSE_CACHE_PG_INIT=false.
--
-- Beveiliging:
-- * Elke rij hoort bij één gebruiker ("scope" = Entra-gebruikers-id).
-- * Row-level security (ook FORCE, dus ook voor de eigenaar): een verbinding ziet en
--   schrijft alleen rijen waarvan scope gelijk is aan app.ls_scope. De server zet die
--   per transactie op de ingelogde gebruiker. Zonder scope zie je niets.
-- * De inhoud (payload) is daarnaast met AES-256-GCM versleuteld met LEGALSENSE_CACHE_KEY
--   (uit Key Vault), met de scope als "associated data": een rij die naar een andere
--   gebruiker wordt gekopieerd, is niet te ontsleutelen.
-- * De gegevens zelf zijn altijd opgehaald met het eigen LegalSense-account van die
--   gebruiker, dus met precies zijn of haar LegalSense-rechten.

CREATE TABLE IF NOT EXISTS ls_cache (
  scope      text        NOT NULL,
  name       text        NOT NULL,
  payload    bytea       NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (scope, name)
);
ALTER TABLE ls_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE ls_cache FORCE ROW LEVEL SECURITY;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'ls_cache' AND policyname = 'ls_cache_own_scope') THEN
    CREATE POLICY ls_cache_own_scope ON ls_cache
      USING (scope = current_setting('app.ls_scope', true))
      WITH CHECK (scope = current_setting('app.ls_scope', true));
  END IF;
END $$;

-- App-rol zonder BYPASSRLS en zonder eigenaarschap van de tabel.
-- Kies een sterk wachtwoord (of gebruik Entra-authenticatie / managed identity).
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'legalsense_app') THEN
    CREATE ROLE legalsense_app LOGIN PASSWORD 'VERVANG-DIT-WACHTWOORD' NOBYPASSRLS;
  END IF;
END $$;
GRANT USAGE ON SCHEMA public TO legalsense_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ls_cache TO legalsense_app;

-- Optioneel onderhoud (als beheerder, bijv. dagelijks met pg_cron):
-- DELETE FROM ls_cache WHERE updated_at < now() - interval '2 days';
