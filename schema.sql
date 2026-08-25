-- =============================================================
-- AVIRAL BAJPAI PORTFOLIO — SUPABASE / POSTGRESQL SCHEMA
-- Compatible with: PostgreSQL 14+ / Supabase
-- =============================================================

-- Enable UUID extension (available on Supabase by default)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================
-- TABLE: portfolio
-- Single-row owner table for global portfolio metadata
-- =============================================================
CREATE TABLE IF NOT EXISTS portfolio (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_name      TEXT        NOT NULL,
  tagline         TEXT,
  about_short     TEXT,
  about_long      TEXT,
  email           TEXT        UNIQUE NOT NULL,
  phone           TEXT,
  location        TEXT,
  github_url      TEXT,
  linkedin_url    TEXT,
  status_label    TEXT        DEFAULT 'Open to Opportunities',
  is_available    BOOLEAN     DEFAULT TRUE,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE portfolio IS 'Global portfolio metadata for the owner';

-- =============================================================
-- TABLE: skills
-- =============================================================
CREATE TABLE IF NOT EXISTS skills (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        NOT NULL REFERENCES portfolio(id) ON DELETE CASCADE,
  category        TEXT        NOT NULL,                     -- e.g. 'Programming', 'Cloud'
  category_icon   TEXT,                                     -- emoji or icon code
  name            TEXT        NOT NULL,                     -- e.g. 'Python'
  proficiency     SMALLINT    CHECK (proficiency BETWEEN 1 AND 5),
  display_order   SMALLINT    DEFAULT 0,
  is_featured     BOOLEAN     DEFAULT FALSE,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE skills IS 'Technical skills grouped by category';
CREATE INDEX idx_skills_portfolio  ON skills(portfolio_id);
CREATE INDEX idx_skills_category   ON skills(category);

-- =============================================================
-- TABLE: education
-- =============================================================
CREATE TABLE IF NOT EXISTS education (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        NOT NULL REFERENCES portfolio(id) ON DELETE CASCADE,
  institution     TEXT        NOT NULL,
  degree          TEXT,                                     -- e.g. 'B.Tech AI/ML'
  field_of_study  TEXT,
  level           TEXT        NOT NULL,                     -- 'secondary', 'higher_secondary', 'undergraduate', etc.
  score           NUMERIC(5,2),                             -- percentage or CGPA
  score_type      TEXT        DEFAULT 'percentage',         -- 'percentage' | 'cgpa'
  start_year      SMALLINT,
  end_year        SMALLINT,
  is_current      BOOLEAN     DEFAULT FALSE,
  description     TEXT,
  location        TEXT,
  display_order   SMALLINT    DEFAULT 0,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE education IS 'Academic history in reverse chronological order';
CREATE INDEX idx_education_portfolio ON education(portfolio_id);

-- =============================================================
-- TABLE: projects
-- =============================================================
CREATE TABLE IF NOT EXISTS projects (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        NOT NULL REFERENCES portfolio(id) ON DELETE CASCADE,
  title           TEXT        NOT NULL,
  slug            TEXT        UNIQUE NOT NULL,              -- URL-friendly identifier
  short_desc      TEXT,
  long_desc       TEXT,
  status          TEXT        DEFAULT 'completed',          -- 'completed' | 'in_progress' | 'archived'
  is_featured     BOOLEAN     DEFAULT FALSE,
  github_url      TEXT,
  live_url        TEXT,
  thumbnail_url   TEXT,
  tags            TEXT[],                                   -- e.g. ['AI', 'Healthcare', 'Python']
  display_order   SMALLINT    DEFAULT 0,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE projects IS 'Portfolio projects with metadata and links';
CREATE INDEX idx_projects_portfolio  ON projects(portfolio_id);
CREATE INDEX idx_projects_featured   ON projects(is_featured) WHERE is_featured = TRUE;

-- =============================================================
-- TABLE: project_tech_stack
-- Many tech entries per project (normalised)
-- =============================================================
CREATE TABLE IF NOT EXISTS project_tech_stack (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id      UUID        NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  layer           TEXT        NOT NULL,                     -- 'frontend' | 'backend' | 'ml' | 'data' | 'devops'
  technology      TEXT        NOT NULL,                     -- e.g. 'React 18'
  display_order   SMALLINT    DEFAULT 0
);

COMMENT ON TABLE project_tech_stack IS 'Technology stack details per project';
CREATE INDEX idx_tech_project ON project_tech_stack(project_id);

-- =============================================================
-- TABLE: achievements
-- =============================================================
CREATE TABLE IF NOT EXISTS achievements (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        NOT NULL REFERENCES portfolio(id) ON DELETE CASCADE,
  title           TEXT        NOT NULL,
  description     TEXT,
  type            TEXT        NOT NULL,                     -- 'certification' | 'award' | 'competition' | 'recognition'
  issuer          TEXT,                                     -- e.g. 'Microsoft'
  credential_id   TEXT,
  credential_url  TEXT,
  issue_date      DATE,
  expiry_date     DATE,
  icon            TEXT,                                     -- emoji
  tags            TEXT[],
  display_order   SMALLINT    DEFAULT 0,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE achievements IS 'Certifications, awards, and competitive achievements';
CREATE INDEX idx_achievements_portfolio ON achievements(portfolio_id);
CREATE INDEX idx_achievements_type      ON achievements(type);

-- =============================================================
-- TABLE: experience
-- =============================================================
CREATE TABLE IF NOT EXISTS experience (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        NOT NULL REFERENCES portfolio(id) ON DELETE CASCADE,
  company         TEXT        NOT NULL,
  role            TEXT        NOT NULL,
  employment_type TEXT        DEFAULT 'full_time',          -- 'full_time' | 'part_time' | 'internship' | 'freelance'
  location        TEXT,
  is_remote       BOOLEAN     DEFAULT FALSE,
  description     TEXT,
  responsibilities TEXT[],
  technologies    TEXT[],
  start_date      DATE        NOT NULL,
  end_date        DATE,
  is_current      BOOLEAN     DEFAULT FALSE,
  display_order   SMALLINT    DEFAULT 0,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE experience IS 'Work and internship experience';
CREATE INDEX idx_experience_portfolio ON experience(portfolio_id);

-- =============================================================
-- TABLE: contact_messages
-- =============================================================
CREATE TABLE IF NOT EXISTS contact_messages (
  id              UUID        PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfolio_id    UUID        REFERENCES portfolio(id) ON DELETE SET NULL,
  sender_name     TEXT        NOT NULL,
  sender_email    TEXT        NOT NULL,
  subject         TEXT,
  message         TEXT        NOT NULL,
  is_read         BOOLEAN     DEFAULT FALSE,
  is_replied      BOOLEAN     DEFAULT FALSE,
  ip_address      INET,
  user_agent      TEXT,
  submitted_at    TIMESTAMPTZ DEFAULT NOW(),
  replied_at      TIMESTAMPTZ
);

COMMENT ON TABLE contact_messages IS 'Inbound contact form submissions from visitors';
CREATE INDEX idx_messages_portfolio  ON contact_messages(portfolio_id);
CREATE INDEX idx_messages_read       ON contact_messages(is_read) WHERE is_read = FALSE;
CREATE INDEX idx_messages_submitted  ON contact_messages(submitted_at DESC);

-- =============================================================
-- ROW LEVEL SECURITY (Supabase RLS)
-- =============================================================

-- Enable RLS on all tables
ALTER TABLE portfolio         ENABLE ROW LEVEL SECURITY;
ALTER TABLE skills            ENABLE ROW LEVEL SECURITY;
ALTER TABLE education         ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects          ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_tech_stack ENABLE ROW LEVEL SECURITY;
ALTER TABLE achievements      ENABLE ROW LEVEL SECURITY;
ALTER TABLE experience        ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_messages  ENABLE ROW LEVEL SECURITY;

-- Public read policies (anonymous visitors can view portfolio data)
CREATE POLICY "Public read portfolio"      ON portfolio         FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read skills"         ON skills            FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read education"      ON education         FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read projects"       ON projects          FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read tech stack"     ON project_tech_stack FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read achievements"   ON achievements      FOR SELECT TO anon USING (TRUE);
CREATE POLICY "Public read experience"     ON experience        FOR SELECT TO anon USING (TRUE);

-- Anyone can insert a contact message (form submission)
CREATE POLICY "Anyone can submit message"  ON contact_messages  FOR INSERT TO anon WITH CHECK (TRUE);

-- Owner can read messages (requires Supabase Auth — replace 'owner-uuid' with actual user UID)
CREATE POLICY "Owner reads messages"       ON contact_messages  FOR SELECT TO authenticated
  USING (auth.uid()::TEXT = (SELECT owner_name FROM portfolio LIMIT 1));

-- =============================================================
-- UPDATED_AT AUTO-TRIGGER
-- =============================================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER portfolio_updated_at
  BEFORE UPDATE ON portfolio
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- =============================================================
-- SEED DATA — Aviral Bajpai's Portfolio
-- =============================================================

-- Insert owner
INSERT INTO portfolio (
  owner_name, tagline, about_short,
  email, phone, location,
  github_url, linkedin_url, status_label
) VALUES (
  'Aviral Bajpai',
  'Builder · Developer · Problem Solver',
  'B.Tech AI/ML student at GLA University, passionate about building intelligent applications and scalable software solutions.',
  'aviralbajpai171280@gmail.com',
  '+91 8887966902',
  'Mathura, India',
  'https://github.com/yashvarshney542007-u',
  'https://www.linkedin.com/in/yashh-varshney-5758a8381',
  'Open to Internships & Opportunities'
);

-- Skills seed
INSERT INTO skills (portfolio_id, category, category_icon, name, proficiency, display_order)
SELECT p.id, cat, icon, skill, prof, ord FROM portfolio p,
(VALUES
  ('Programming',        '💻', 'Python',            4, 1),
  ('Programming',        '💻', 'JavaScript',         3, 2),
  ('Programming',        '💻', 'HTML5',              4, 3),
  ('Programming',        '💻', 'CSS3',               4, 4),
  ('Backend',            '⚙️', 'Django',             3, 5),
  ('Backend',            '⚙️', 'FastAPI',            3, 6),
  ('Backend',            '⚙️', 'REST APIs',          3, 7),
  ('AI / Machine Learning','🧠','Scikit-learn',      3, 8),
  ('AI / Machine Learning','🧠','Pandas',            3, 9),
  ('AI / Machine Learning','🧠','NumPy',             3, 10),
  ('Cloud',              '☁️', 'Microsoft Azure',    3, 11),
  ('Cloud',              '☁️', 'Cloud Computing',    3, 12),
  ('Tools',              '🛠️', 'Git & GitHub',       4, 13),
  ('Tools',              '🛠️', 'Canva',              3, 14),
  ('Frontend',           '🎨', 'React 18',           3, 15),
  ('Frontend',           '🎨', 'Axios',              3, 16)
) AS v(cat, icon, skill, prof, ord)
LIMIT 16;

-- Education seed
INSERT INTO education (portfolio_id, institution, degree, field_of_study, level, score, score_type, start_year, end_year, is_current, display_order)
SELECT p.id, inst, deg, field, lvl, sc, stype, sy, ey, curr, ord FROM portfolio p,
(VALUES
  ('GLA University',             'Bachelor of Technology', 'Artificial Intelligence & Machine Learning', 'undergraduate', NULL, 'cgpa',      2025, 2029, TRUE,  1),
  ('City Montessori School',     'Higher Secondary (Class 12)', 'Science - PCM',                          'higher_secondary', 88.75, 'percentage', 2023, 2025, FALSE, 2),
  ('City Montessori School',     'Secondary (Class 10)',   'General',                                    'secondary',    92.00, 'percentage', 2021, 2023, FALSE, 3)
) AS v(inst, deg, field, lvl, sc, stype, sy, ey, curr, ord);

-- Projects seed
INSERT INTO projects (portfolio_id, title, slug, short_desc, status, is_featured, github_url, tags, display_order)
SELECT p.id,
  'Diabetes Risk Checker',
  'diabetes-risk-checker',
  'AI-powered healthcare web app predicting diabetes risk using clinical parameters and a Random Forest ML model.',
  'completed',
  TRUE,
  'https://github.com/yashvarshney542007-u/Diabetes-Risk-Checker',
  ARRAY['AI', 'Healthcare', 'FastAPI', 'React', 'Machine Learning', 'Python'],
  1
FROM portfolio p;

-- Tech stack for project
INSERT INTO project_tech_stack (project_id, layer, technology, display_order)
SELECT pr.id, layer, tech, ord FROM projects pr,
(VALUES
  ('frontend', 'React 18', 1),
  ('frontend', 'Axios',    2),
  ('backend',  'FastAPI',  3),
  ('backend',  'Uvicorn',  4),
  ('backend',  'Pydantic', 5),
  ('ml',       'Scikit-learn',     6),
  ('ml',       'Random Forest',    7),
  ('ml',       'Joblib',           8),
  ('data',     'Pandas',           9),
  ('data',     'NumPy',           10)
) AS v(layer, tech, ord)
WHERE pr.slug = 'diabetes-risk-checker';

-- Achievements seed
INSERT INTO achievements (portfolio_id, title, description, type, issuer, issue_date, icon, tags, display_order)
SELECT p.id, title, desc_, type_, issuer_, dt, icon_, tags_, ord FROM portfolio p,
(VALUES
  (
    'Microsoft Azure Fundamentals (AZ-900)',
    'Earned the AZ-900 certification from Microsoft, validating foundational knowledge of cloud concepts, Azure services, pricing, SLA, and governance tools.',
    'certification',
    'Microsoft',
    '2025-01-01'::DATE,
    '☁️',
    ARRAY['Microsoft', 'Azure', 'Cloud', 'AZ-900'],
    1
  ),
  (
    '12-Hour Pitchathon — Atal Innovation Mission',
    'Successfully completed an intensive 12-hour Pitchathon, demonstrating product thinking, problem-solving, and communication skills in a startup-style competitive environment.',
    'competition',
    'Atal Innovation Mission',
    '2025-01-01'::DATE,
    '🏆',
    ARRAY['Hackathon', 'Innovation', 'Pitching', 'Startup'],
    2
  )
) AS v(title, desc_, type_, issuer_, dt, icon_, tags_, ord);

-- =============================================================
-- VIEWS (optional convenience)
-- =============================================================

-- Public portfolio view (sanitised, no internal fields)
CREATE OR REPLACE VIEW public_portfolio AS
SELECT
  p.owner_name,
  p.tagline,
  p.about_short,
  p.email,
  p.location,
  p.github_url,
  p.linkedin_url,
  p.status_label,
  p.is_available,
  json_agg(DISTINCT jsonb_build_object(
    'category', s.category,
    'name', s.name,
    'proficiency', s.proficiency
  )) FILTER (WHERE s.id IS NOT NULL) AS skills,
  json_agg(DISTINCT jsonb_build_object(
    'title', pr.title,
    'slug', pr.slug,
    'short_desc', pr.short_desc,
    'github_url', pr.github_url,
    'tags', pr.tags
  )) FILTER (WHERE pr.id IS NOT NULL AND pr.is_featured = TRUE) AS featured_projects
FROM portfolio p
LEFT JOIN skills       s  ON s.portfolio_id  = p.id
LEFT JOIN projects     pr ON pr.portfolio_id = p.id
GROUP BY p.id;

-- =============================================================
-- ER DIAGRAM (textual representation)
-- =============================================================
/*
  portfolio
  ─────────────────────────
  id (PK)
  owner_name, tagline, about_*, email, phone, location,
  github_url, linkedin_url, status_label, is_available
  timestamps

        │
        ├──────────────────────────────────────────────────────┐
        │                   ONE portfolio                       │
        ▼                   HAS MANY:                         │
  skills                                                       │
  ──────────────────────────                                   │
  id (PK)                                                      │
  portfolio_id (FK → portfolio.id)                             │
  category, category_icon, name, proficiency                   │
                                                               │
  education                                                    │
  ──────────────────────────                                   │
  id (PK)                                                      │
  portfolio_id (FK → portfolio.id)                             │
  institution, degree, field_of_study, level                   │
  score, score_type, start_year, end_year, is_current          │
                                                               │
  projects ──────────────────────────────────────────────────┐ │
  ──────────────────────────                                 │ │
  id (PK)                                                    │ │
  portfolio_id (FK → portfolio.id)                           │ │
  title, slug, short_desc, long_desc, status, is_featured    │ │
  github_url, live_url, thumbnail_url, tags                  │ │
                                                             │ │
  project_tech_stack                                         │ │
  ──────────────────────────                                 │ │
  id (PK)                                                    │ │
  project_id (FK → projects.id) ◄────────────────────────────┘ │
  layer, technology, display_order                              │
                                                               │
  achievements                                                 │
  ──────────────────────────                                   │
  id (PK)                                                      │
  portfolio_id (FK → portfolio.id)                             │
  title, description, type, issuer, credential_id              │
  issue_date, expiry_date, icon, tags                          │
                                                               │
  experience                                                   │
  ──────────────────────────                                   │
  id (PK)                                                      │
  portfolio_id (FK → portfolio.id)                             │
  company, role, employment_type, location                     │
  responsibilities[], technologies[], start_date, end_date     │
                                                               │
  contact_messages ◄─────────────────────────────────────────┘
  ──────────────────────────
  id (PK)
  portfolio_id (FK → portfolio.id, NULLABLE)
  sender_name, sender_email, subject, message
  is_read, is_replied, ip_address, submitted_at
*/
