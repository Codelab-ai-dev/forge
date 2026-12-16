ALTER TABLE "training_programs" ADD COLUMN "owner_user_id" uuid;--> statement-breakpoint
ALTER TABLE "training_programs" ADD COLUMN "assigned_by_user_id" uuid;--> statement-breakpoint
ALTER TABLE "training_programs" ADD CONSTRAINT "training_programs_owner_user_id_users_id_fk" FOREIGN KEY ("owner_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "training_programs" ADD CONSTRAINT "training_programs_assigned_by_user_id_users_id_fk" FOREIGN KEY ("assigned_by_user_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "training_programs_by_owner" ON "training_programs" USING btree ("owner_user_id");
