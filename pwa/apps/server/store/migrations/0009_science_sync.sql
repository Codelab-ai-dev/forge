-- PubMed sync metadata. Only bibliographic fields: no author names.
ALTER TABLE research ADD COLUMN journal text;
--> statement-breakpoint
ALTER TABLE research ADD COLUMN published text;
--> statement-breakpoint
ALTER TABLE research ADD COLUMN doi text;
--> statement-breakpoint
ALTER TABLE research ADD COLUMN publication_types text[] NOT NULL DEFAULT '{}';
--> statement-breakpoint
ALTER TABLE research ADD COLUMN source text NOT NULL DEFAULT 'seed';
--> statement-breakpoint
ALTER TABLE research ADD COLUMN imported_at timestamptz;
--> statement-breakpoint
ALTER TABLE research ADD CONSTRAINT research_state CHECK (state IN ('pending', 'approved', 'rejected', 'withdrawn'));
--> statement-breakpoint
ALTER TABLE research ADD CONSTRAINT research_source CHECK (source IN ('seed', 'pubmed'));
--> statement-breakpoint
CREATE UNIQUE INDEX research_doi ON research (lower(doi)) WHERE doi IS NOT NULL;
--> statement-breakpoint
CREATE INDEX research_state_updated ON research (state, updated DESC);
