CREATE TABLE "coach_invites" (
	"id" uuid PRIMARY KEY NOT NULL,
	"coach_user_id" uuid NOT NULL,
	"code" text NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"used_at" timestamp with time zone,
	"used_by_athlete_id" uuid,
	CONSTRAINT "coach_invites_code_unique" UNIQUE("code")
);
--> statement-breakpoint
CREATE TABLE "coach_links" (
	"id" uuid PRIMARY KEY NOT NULL,
	"coach_user_id" uuid NOT NULL,
	"athlete_id" uuid NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "coach_links_pair" UNIQUE("coach_user_id","athlete_id")
);
--> statement-breakpoint
ALTER TABLE "coach_invites" ADD CONSTRAINT "coach_invites_coach_user_id_users_id_fk" FOREIGN KEY ("coach_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "coach_invites" ADD CONSTRAINT "coach_invites_used_by_athlete_id_athletes_id_fk" FOREIGN KEY ("used_by_athlete_id") REFERENCES "public"."athletes"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "coach_links" ADD CONSTRAINT "coach_links_coach_user_id_users_id_fk" FOREIGN KEY ("coach_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "coach_links" ADD CONSTRAINT "coach_links_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "coach_links_by_athlete" ON "coach_links" USING btree ("athlete_id");--> statement-breakpoint
CREATE INDEX "coach_invites_by_coach" ON "coach_invites" USING btree ("coach_user_id");
