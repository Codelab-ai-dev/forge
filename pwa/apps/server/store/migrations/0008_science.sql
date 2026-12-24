CREATE TABLE research (pmid text PRIMARY KEY,title text NOT NULL,state text NOT NULL DEFAULT 'pending',topic text NOT NULL DEFAULT 'general',finding text NOT NULL DEFAULT '',updated timestamptz DEFAULT now());
INSERT INTO research(pmid,title,state,topic,finding) VALUES
('41843416','ACSM 2026 · Resistance Training Prescription','approved','general','Healthy adults, overview of reviews. Heavier loading favored maximal strength, greater weekly volume favored hypertrophy. These are trends, not individual minimums.'),
('34757594','Schumann et al. · Concurrent aerobic and strength training','approved','power','Adult concurrent training studies. Explosive strength gains may be attenuated especially in the same session. Consider separating endurance and power work when practical.');
CREATE TABLE science_events(id bigserial PRIMARY KEY, athlete_id uuid REFERENCES athletes(id) ON DELETE CASCADE, action text NOT NULL, ref text NOT NULL, data jsonb NOT NULL, logged timestamptz DEFAULT now());
CREATE INDEX science_history ON science_events(athlete_id,action,ref,id DESC);
ALTER TABLE ai_generations DROP CONSTRAINT ai_generations_kind;
ALTER TABLE ai_generations ADD CONSTRAINT ai_generations_kind CHECK(kind IN ('week','session','program','chat'));
