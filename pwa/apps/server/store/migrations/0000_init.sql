CREATE TABLE "athlete_measurements" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"measured_on" date NOT NULL,
	"weight_kg" double precision,
	"waist_cm" double precision,
	"hip_cm" double precision,
	"chest_cm" double precision,
	"arm_cm" double precision,
	"thigh_cm" double precision,
	"body_fat_percent" double precision,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "measurements_weight" CHECK (("athlete_measurements"."weight_kg" is null or "athlete_measurements"."weight_kg" > 0)),
	CONSTRAINT "measurements_body_fat" CHECK (("athlete_measurements"."body_fat_percent" is null or "athlete_measurements"."body_fat_percent" between 1 and 70))
);
--> statement-breakpoint
CREATE TABLE "athletes" (
	"id" uuid PRIMARY KEY NOT NULL,
	"user_id" uuid NOT NULL,
	"display_name" text NOT NULL,
	"birth_year" integer,
	"height_cm" double precision,
	"experience_level" text NOT NULL,
	"experience_notes" text,
	"gym_days_per_week" integer NOT NULL,
	"cardio_baseline" text NOT NULL,
	"current_sport" text,
	"injury_notes" text,
	"goals" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"preferred_unit" text DEFAULT 'kg' NOT NULL,
	"barbell_increment_kg" double precision DEFAULT 2.5 NOT NULL,
	"dumbbell_increment_kg" double precision DEFAULT 2 NOT NULL,
	"machine_increment_kg" double precision DEFAULT 5 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "athletes_user_id_unique" UNIQUE("user_id"),
	CONSTRAINT "athletes_name_length" CHECK (char_length("athletes"."display_name") between 1 and 80),
	CONSTRAINT "athletes_gym_days" CHECK ("athletes"."gym_days_per_week" between 1 and 7),
	CONSTRAINT "athletes_experience" CHECK ("athletes"."experience_level" in ('beginner', 'returning', 'intermediate', 'advanced')),
	CONSTRAINT "athletes_cardio" CHECK ("athletes"."cardio_baseline" in ('low', 'moderate', 'high')),
	CONSTRAINT "athletes_unit" CHECK ("athletes"."preferred_unit" in ('kg', 'lb'))
);
--> statement-breakpoint
CREATE TABLE "auth_sessions" (
	"token_hash" text PRIMARY KEY NOT NULL,
	"user_id" uuid NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"expires_at" timestamp with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "cardio_intervals" (
	"id" uuid PRIMARY KEY NOT NULL,
	"cardio_session_id" uuid NOT NULL,
	"sort_order" integer NOT NULL,
	"kind" text NOT NULL,
	"modality" text NOT NULL,
	"duration_seconds" integer NOT NULL,
	"distance_meters" double precision,
	"rpe" integer,
	"notes" text,
	CONSTRAINT "intervals_kind" CHECK ("cardio_intervals"."kind" in ('warmup', 'work', 'recovery', 'cooldown')),
	CONSTRAINT "intervals_modality" CHECK ("cardio_intervals"."modality" in ('walk', 'run', 'bike', 'elliptical', 'rower', 'other'))
);
--> statement-breakpoint
CREATE TABLE "cardio_prescriptions" (
	"id" uuid PRIMARY KEY NOT NULL,
	"template_id" uuid NOT NULL,
	"from_week" integer NOT NULL,
	"to_week" integer NOT NULL,
	"modality" text NOT NULL,
	"target_minutes" integer,
	"warmup_minutes" integer,
	"cooldown_minutes" integer,
	"repeats" integer,
	"work_seconds" integer,
	"recovery_seconds" integer,
	"description" text NOT NULL,
	CONSTRAINT "cardio_prescriptions_modality" CHECK ("cardio_prescriptions"."modality" in ('walk', 'run', 'bike', 'elliptical', 'rower', 'other'))
);
--> statement-breakpoint
CREATE TABLE "cardio_sessions" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"scheduled_workout_id" uuid,
	"workout_session_id" uuid,
	"modality" text NOT NULL,
	"modality_label" text,
	"performed_on" date NOT NULL,
	"started_at" timestamp with time zone,
	"duration_seconds" integer NOT NULL,
	"distance_meters" double precision,
	"avg_heart_rate" integer,
	"max_heart_rate" integer,
	"session_rpe" integer,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "cardio_duration" CHECK ("cardio_sessions"."duration_seconds" > 0),
	CONSTRAINT "cardio_avg_hr" CHECK (("cardio_sessions"."avg_heart_rate" is null or "cardio_sessions"."avg_heart_rate" between 25 and 250)),
	CONSTRAINT "cardio_max_hr" CHECK (("cardio_sessions"."max_heart_rate" is null or "cardio_sessions"."max_heart_rate" between 25 and 250)),
	CONSTRAINT "cardio_rpe" CHECK (("cardio_sessions"."session_rpe" is null or "cardio_sessions"."session_rpe" between 1 and 10)),
	CONSTRAINT "cardio_modality" CHECK ("cardio_sessions"."modality" in ('walk', 'run', 'bike', 'elliptical', 'rower', 'other'))
);
--> statement-breakpoint
CREATE TABLE "exercise_alternatives" (
	"exercise_id" uuid NOT NULL,
	"alternative_id" uuid NOT NULL,
	"reason" text,
	CONSTRAINT "exercise_alternatives_exercise_id_alternative_id_pk" PRIMARY KEY("exercise_id","alternative_id")
);
--> statement-breakpoint
CREATE TABLE "exercises" (
	"id" uuid PRIMARY KEY NOT NULL,
	"seed_key" text,
	"owner_user_id" uuid,
	"name" text NOT NULL,
	"category" text NOT NULL,
	"body_region" text NOT NULL,
	"primary_muscles" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"secondary_muscles" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"load_type" text NOT NULL,
	"is_unilateral" boolean DEFAULT false NOT NULL,
	"allows_one_rep_max_estimate" boolean DEFAULT false NOT NULL,
	"description" text,
	"instructions" text,
	"is_custom" boolean DEFAULT false NOT NULL,
	"archived_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "exercises_seed_key_unique" UNIQUE("seed_key"),
	CONSTRAINT "exercises_name_length" CHECK (char_length("exercises"."name") between 1 and 120),
	CONSTRAINT "exercises_category" CHECK ("exercises"."category" in ('strength', 'core', 'carry', 'plyometric', 'cardio')),
	CONSTRAINT "exercises_region" CHECK ("exercises"."body_region" in ('upper', 'lower', 'core', 'fullBody')),
	CONSTRAINT "exercises_load_type" CHECK ("exercises"."load_type" in ('barbellTotal', 'dumbbellEach', 'machine', 'bodyweight', 'bodyweightAssisted', 'bodyweightPlusLoad', 'band'))
);
--> statement-breakpoint
CREATE TABLE "mobility_exercises" (
	"id" uuid PRIMARY KEY NOT NULL,
	"seed_key" text,
	"owner_user_id" uuid,
	"name" text NOT NULL,
	"zone" text NOT NULL,
	"description" text NOT NULL,
	"instructions" text NOT NULL,
	"initial_dosage" text NOT NULL,
	"common_errors" text NOT NULL,
	"variants" text NOT NULL,
	"level" text NOT NULL,
	"source_reference" text,
	"is_custom" boolean DEFAULT false NOT NULL,
	"archived_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "mobility_exercises_seed_key_unique" UNIQUE("seed_key"),
	CONSTRAINT "mobility_level" CHECK ("mobility_exercises"."level" in ('basic', 'intermediate', 'advanced'))
);
--> statement-breakpoint
CREATE TABLE "mobility_session_entries" (
	"id" uuid PRIMARY KEY NOT NULL,
	"mobility_session_id" uuid NOT NULL,
	"mobility_exercise_id" uuid NOT NULL,
	"name_snapshot" text NOT NULL,
	"sort_order" integer NOT NULL,
	"prescribed" text,
	"completed" boolean DEFAULT false NOT NULL,
	"sets_done" integer,
	"notes" text
);
--> statement-breakpoint
CREATE TABLE "mobility_sessions" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"scheduled_workout_id" uuid,
	"performed_on" date NOT NULL,
	"started_at" timestamp with time zone,
	"ended_at" timestamp with time zone,
	"duration_seconds" integer,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "personal_records" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"exercise_id" uuid NOT NULL,
	"record_type" text NOT NULL,
	"value" double precision NOT NULL,
	"weight" double precision,
	"reps" integer,
	"unit" text NOT NULL,
	"workout_set_id" uuid,
	"achieved_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "records_type" CHECK ("personal_records"."record_type" in ('maxWeight', 'estimatedOneRepMax', 'maxRepsAtWeight'))
);
--> statement-breakpoint
CREATE TABLE "processed_mutations" (
	"id" uuid PRIMARY KEY NOT NULL,
	"user_id" uuid NOT NULL,
	"result" jsonb,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "progression_recommendations" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"exercise_id" uuid NOT NULL,
	"based_on_session_id" uuid,
	"kind" text NOT NULL,
	"current_weight" double precision,
	"proposed_weight" double precision,
	"proposed_sets" integer,
	"unit" text NOT NULL,
	"explanation" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"status" text NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"decided_at" timestamp with time zone,
	CONSTRAINT "recommendations_kind" CHECK ("progression_recommendations"."kind" in ('increase', 'hold', 'decrease', 'reduceSets')),
	CONSTRAINT "recommendations_status" CHECK ("progression_recommendations"."status" in ('pending', 'accepted', 'rejected'))
);
--> statement-breakpoint
CREATE TABLE "recovery_checkins" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"date" date NOT NULL,
	"sleep_hours" double precision,
	"sleep_quality" integer,
	"energy" integer,
	"fatigue" integer,
	"soreness" integer,
	"stress" integer,
	"joint_discomfort" boolean DEFAULT false NOT NULL,
	"discomfort_locations" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"discomfort_alters_movement" boolean DEFAULT false NOT NULL,
	"comments" text,
	"assessed_status" text,
	"assessment_reasons" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"decision" text,
	"decision_note" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "recovery_checkins_per_day" UNIQUE("athlete_id","date"),
	CONSTRAINT "checkins_sleep_hours" CHECK (("recovery_checkins"."sleep_hours" is null or "recovery_checkins"."sleep_hours" between 0 and 24)),
	CONSTRAINT "checkins_sleep_quality" CHECK (("recovery_checkins"."sleep_quality" is null or "recovery_checkins"."sleep_quality" between 1 and 5)),
	CONSTRAINT "checkins_energy" CHECK (("recovery_checkins"."energy" is null or "recovery_checkins"."energy" between 1 and 5)),
	CONSTRAINT "checkins_fatigue" CHECK (("recovery_checkins"."fatigue" is null or "recovery_checkins"."fatigue" between 1 and 5)),
	CONSTRAINT "checkins_soreness" CHECK (("recovery_checkins"."soreness" is null or "recovery_checkins"."soreness" between 0 and 10)),
	CONSTRAINT "checkins_stress" CHECK (("recovery_checkins"."stress" is null or "recovery_checkins"."stress" between 1 and 5)),
	CONSTRAINT "checkins_status" CHECK (("recovery_checkins"."assessed_status" is null or "recovery_checkins"."assessed_status" in ('normal', 'caution', 'priorityRecovery'))),
	CONSTRAINT "checkins_decision" CHECK (("recovery_checkins"."decision" is null or "recovery_checkins"."decision" in ('followed', 'modified', 'ignored')))
);
--> statement-breakpoint
CREATE TABLE "scheduled_workouts" (
	"id" uuid PRIMARY KEY NOT NULL,
	"program_id" uuid NOT NULL,
	"template_id" uuid,
	"cycle" integer NOT NULL,
	"week_number" integer NOT NULL,
	"name_snapshot" text NOT NULL,
	"session_type" text NOT NULL,
	"scheduled_date" date NOT NULL,
	"original_date" date NOT NULL,
	"status" text NOT NULL,
	"rescheduled_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "scheduled_session_type" CHECK ("scheduled_workouts"."session_type" in ('strength', 'mobility', 'conditioning', 'soccer', 'rest')),
	CONSTRAINT "scheduled_status" CHECK ("scheduled_workouts"."status" in ('scheduled', 'inProgress', 'completed', 'partial', 'skipped'))
);
--> statement-breakpoint
CREATE TABLE "soccer_performance_sessions" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"scheduled_workout_id" uuid,
	"kind" text NOT NULL,
	"performed_on" date NOT NULL,
	"duration_seconds" integer NOT NULL,
	"work_seconds" integer,
	"recovery_seconds" integer,
	"session_rpe" integer,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "soccer_rpe" CHECK (("soccer_performance_sessions"."session_rpe" is null or "soccer_performance_sessions"."session_rpe" between 1 and 10)),
	CONSTRAINT "soccer_kind" CHECK ("soccer_performance_sessions"."kind" in ('acceleration', 'changeOfDirection', 'sprints', 'runningTechnique', 'lowPlyometrics', 'intermittentRunning', 'ballWork', 'teamTraining', 'smallSidedGames'))
);
--> statement-breakpoint
CREATE TABLE "sprint_records" (
	"id" uuid PRIMARY KEY NOT NULL,
	"soccer_session_id" uuid NOT NULL,
	"sort_order" integer NOT NULL,
	"drill" text NOT NULL,
	"repetitions" integer DEFAULT 1 NOT NULL,
	"distance_meters" double precision,
	"time_seconds" double precision,
	"rest_seconds" integer,
	"notes" text,
	CONSTRAINT "sprints_drill" CHECK ("sprint_records"."drill" in ('acceleration10m', 'acceleration20m', 'deceleration', 'changeOfDirection', 'sprint', 'jump'))
);
--> statement-breakpoint
CREATE TABLE "training_phases" (
	"id" uuid PRIMARY KEY NOT NULL,
	"program_id" uuid NOT NULL,
	"phase_number" integer NOT NULL,
	"name" text NOT NULL,
	"goals" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"start_week" integer NOT NULL,
	"end_week" integer NOT NULL,
	CONSTRAINT "training_phases_number" UNIQUE("program_id","phase_number"),
	CONSTRAINT "phases_weeks" CHECK ("training_phases"."end_week" >= "training_phases"."start_week")
);
--> statement-breakpoint
CREATE TABLE "training_programs" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid,
	"source_program_id" uuid,
	"seed_key" text,
	"name" text NOT NULL,
	"description" text,
	"goals" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"duration_weeks" integer NOT NULL,
	"start_date" date,
	"status" text NOT NULL,
	"cycle" integer DEFAULT 1 NOT NULL,
	"paused_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "programs_name_length" CHECK (char_length("training_programs"."name") between 1 and 120),
	CONSTRAINT "programs_duration" CHECK ("training_programs"."duration_weeks" between 1 and 104),
	CONSTRAINT "programs_status" CHECK ("training_programs"."status" in ('draft', 'active', 'paused', 'completed', 'archived'))
);
--> statement-breakpoint
CREATE TABLE "training_weeks" (
	"id" uuid PRIMARY KEY NOT NULL,
	"program_id" uuid NOT NULL,
	"phase_id" uuid NOT NULL,
	"week_number" integer NOT NULL,
	"is_deload" boolean DEFAULT false NOT NULL,
	"main_sets_min" integer NOT NULL,
	"main_sets_max" integer NOT NULL,
	"main_reps_min" integer NOT NULL,
	"main_reps_max" integer NOT NULL,
	"rir_min" integer NOT NULL,
	"rir_max" integer NOT NULL,
	"accessory_sets_cap" integer NOT NULL,
	"cardio_target_minutes" integer,
	"notes" text,
	CONSTRAINT "training_weeks_number" UNIQUE("program_id","week_number"),
	CONSTRAINT "weeks_sets" CHECK ("training_weeks"."main_sets_max" >= "training_weeks"."main_sets_min" and "training_weeks"."main_sets_min" >= 1),
	CONSTRAINT "weeks_reps" CHECK ("training_weeks"."main_reps_max" >= "training_weeks"."main_reps_min" and "training_weeks"."main_reps_min" >= 1),
	CONSTRAINT "weeks_rir" CHECK ("training_weeks"."rir_max" >= "training_weeks"."rir_min" and "training_weeks"."rir_min" >= 0)
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY NOT NULL,
	"email" text NOT NULL,
	"password_hash" text NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
CREATE TABLE "workout_session_exercises" (
	"id" uuid PRIMARY KEY NOT NULL,
	"session_id" uuid NOT NULL,
	"exercise_id" uuid NOT NULL,
	"substituted_exercise_id" uuid,
	"name_snapshot" text NOT NULL,
	"load_type" text NOT NULL,
	"is_unilateral" boolean DEFAULT false NOT NULL,
	"role" text,
	"sort_order" integer NOT NULL,
	"target_sets" integer,
	"target_reps_min" integer,
	"target_reps_max" integer,
	"target_rir_min" integer,
	"target_rir_max" integer,
	"target_rest_seconds" integer,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "workout_sessions" (
	"id" uuid PRIMARY KEY NOT NULL,
	"athlete_id" uuid NOT NULL,
	"scheduled_workout_id" uuid,
	"program_id" uuid,
	"name_snapshot" text NOT NULL,
	"session_type" text NOT NULL,
	"week_number" integer,
	"performed_on" date NOT NULL,
	"status" text NOT NULL,
	"started_at" timestamp with time zone NOT NULL,
	"ended_at" timestamp with time zone,
	"paused_at" timestamp with time zone,
	"paused_total_seconds" integer DEFAULT 0 NOT NULL,
	"rest_ends_at" timestamp with time zone,
	"rest_paused_remaining_seconds" integer,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "sessions_type" CHECK ("workout_sessions"."session_type" in ('strength', 'mobility', 'conditioning', 'soccer', 'rest')),
	CONSTRAINT "sessions_status" CHECK ("workout_sessions"."status" in ('inProgress', 'paused', 'completed', 'partial', 'cancelled'))
);
--> statement-breakpoint
CREATE TABLE "workout_sets" (
	"id" uuid PRIMARY KEY NOT NULL,
	"session_exercise_id" uuid NOT NULL,
	"set_number" integer NOT NULL,
	"set_type" text NOT NULL,
	"status" text NOT NULL,
	"weight" double precision,
	"unit" text NOT NULL,
	"target_reps" integer,
	"reps" integer,
	"duration_seconds" integer,
	"distance_meters" integer,
	"per_side" boolean DEFAULT false NOT NULL,
	"rir" integer,
	"rpe" double precision,
	"rest_target_seconds" integer,
	"rest_actual_seconds" integer,
	"completed_at" timestamp with time zone,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"edited_at" timestamp with time zone,
	CONSTRAINT "sets_reps" CHECK (("workout_sets"."reps" is null or "workout_sets"."reps" >= 0)),
	CONSTRAINT "sets_rir" CHECK (("workout_sets"."rir" is null or "workout_sets"."rir" between 0 and 10)),
	CONSTRAINT "sets_rpe" CHECK (("workout_sets"."rpe" is null or "workout_sets"."rpe" between 1 and 10)),
	CONSTRAINT "sets_type" CHECK ("workout_sets"."set_type" in ('warmup', 'approach', 'working', 'backoff', 'failure')),
	CONSTRAINT "sets_status" CHECK ("workout_sets"."status" in ('planned', 'completed', 'skipped')),
	CONSTRAINT "sets_unit" CHECK ("workout_sets"."unit" in ('kg', 'lb'))
);
--> statement-breakpoint
CREATE TABLE "workout_template_exercises" (
	"id" uuid PRIMARY KEY NOT NULL,
	"template_id" uuid NOT NULL,
	"exercise_id" uuid,
	"mobility_exercise_id" uuid,
	"sort_order" integer NOT NULL,
	"role" text NOT NULL,
	"base_sets" integer NOT NULL,
	"base_reps_min" integer,
	"base_reps_max" integer,
	"duration_seconds" integer,
	"distance_meters" integer,
	"rest_seconds" integer,
	"per_side" boolean DEFAULT false NOT NULL,
	"from_week" integer,
	"to_week" integer,
	"notes" text,
	CONSTRAINT "template_exercises_one_ref" CHECK (("workout_template_exercises"."exercise_id" is null) <> ("workout_template_exercises"."mobility_exercise_id" is null)),
	CONSTRAINT "template_exercises_sets" CHECK ("workout_template_exercises"."base_sets" >= 1),
	CONSTRAINT "template_exercises_role" CHECK ("workout_template_exercises"."role" in ('primary', 'secondary', 'accessory'))
);
--> statement-breakpoint
CREATE TABLE "workout_templates" (
	"id" uuid PRIMARY KEY NOT NULL,
	"program_id" uuid NOT NULL,
	"seed_key" text,
	"name" text NOT NULL,
	"focus" text,
	"session_type" text NOT NULL,
	"weekday" integer NOT NULL,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"estimated_minutes" integer,
	"is_leg_demanding" boolean DEFAULT false NOT NULL,
	"notes" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "templates_weekday" CHECK ("workout_templates"."weekday" between 1 and 7),
	CONSTRAINT "templates_session_type" CHECK ("workout_templates"."session_type" in ('strength', 'mobility', 'conditioning', 'soccer', 'rest'))
);
--> statement-breakpoint
ALTER TABLE "athlete_measurements" ADD CONSTRAINT "athlete_measurements_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "athletes" ADD CONSTRAINT "athletes_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "auth_sessions" ADD CONSTRAINT "auth_sessions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cardio_intervals" ADD CONSTRAINT "cardio_intervals_cardio_session_id_cardio_sessions_id_fk" FOREIGN KEY ("cardio_session_id") REFERENCES "public"."cardio_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cardio_prescriptions" ADD CONSTRAINT "cardio_prescriptions_template_id_workout_templates_id_fk" FOREIGN KEY ("template_id") REFERENCES "public"."workout_templates"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cardio_sessions" ADD CONSTRAINT "cardio_sessions_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cardio_sessions" ADD CONSTRAINT "cardio_sessions_scheduled_workout_id_scheduled_workouts_id_fk" FOREIGN KEY ("scheduled_workout_id") REFERENCES "public"."scheduled_workouts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cardio_sessions" ADD CONSTRAINT "cardio_sessions_workout_session_id_workout_sessions_id_fk" FOREIGN KEY ("workout_session_id") REFERENCES "public"."workout_sessions"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "exercise_alternatives" ADD CONSTRAINT "exercise_alternatives_exercise_id_exercises_id_fk" FOREIGN KEY ("exercise_id") REFERENCES "public"."exercises"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "exercise_alternatives" ADD CONSTRAINT "exercise_alternatives_alternative_id_exercises_id_fk" FOREIGN KEY ("alternative_id") REFERENCES "public"."exercises"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "exercises" ADD CONSTRAINT "exercises_owner_user_id_users_id_fk" FOREIGN KEY ("owner_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "mobility_exercises" ADD CONSTRAINT "mobility_exercises_owner_user_id_users_id_fk" FOREIGN KEY ("owner_user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "mobility_session_entries" ADD CONSTRAINT "mobility_session_entries_mobility_session_id_mobility_sessions_id_fk" FOREIGN KEY ("mobility_session_id") REFERENCES "public"."mobility_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "mobility_session_entries" ADD CONSTRAINT "mobility_session_entries_mobility_exercise_id_mobility_exercises_id_fk" FOREIGN KEY ("mobility_exercise_id") REFERENCES "public"."mobility_exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "mobility_sessions" ADD CONSTRAINT "mobility_sessions_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "mobility_sessions" ADD CONSTRAINT "mobility_sessions_scheduled_workout_id_scheduled_workouts_id_fk" FOREIGN KEY ("scheduled_workout_id") REFERENCES "public"."scheduled_workouts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "personal_records" ADD CONSTRAINT "personal_records_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "personal_records" ADD CONSTRAINT "personal_records_exercise_id_exercises_id_fk" FOREIGN KEY ("exercise_id") REFERENCES "public"."exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "personal_records" ADD CONSTRAINT "personal_records_workout_set_id_workout_sets_id_fk" FOREIGN KEY ("workout_set_id") REFERENCES "public"."workout_sets"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "processed_mutations" ADD CONSTRAINT "processed_mutations_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "progression_recommendations" ADD CONSTRAINT "progression_recommendations_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "progression_recommendations" ADD CONSTRAINT "progression_recommendations_exercise_id_exercises_id_fk" FOREIGN KEY ("exercise_id") REFERENCES "public"."exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "progression_recommendations" ADD CONSTRAINT "progression_recommendations_based_on_session_id_workout_sessions_id_fk" FOREIGN KEY ("based_on_session_id") REFERENCES "public"."workout_sessions"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "recovery_checkins" ADD CONSTRAINT "recovery_checkins_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "scheduled_workouts" ADD CONSTRAINT "scheduled_workouts_program_id_training_programs_id_fk" FOREIGN KEY ("program_id") REFERENCES "public"."training_programs"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "scheduled_workouts" ADD CONSTRAINT "scheduled_workouts_template_id_workout_templates_id_fk" FOREIGN KEY ("template_id") REFERENCES "public"."workout_templates"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "soccer_performance_sessions" ADD CONSTRAINT "soccer_performance_sessions_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "soccer_performance_sessions" ADD CONSTRAINT "soccer_performance_sessions_scheduled_workout_id_scheduled_workouts_id_fk" FOREIGN KEY ("scheduled_workout_id") REFERENCES "public"."scheduled_workouts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sprint_records" ADD CONSTRAINT "sprint_records_soccer_session_id_soccer_performance_sessions_id_fk" FOREIGN KEY ("soccer_session_id") REFERENCES "public"."soccer_performance_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "training_phases" ADD CONSTRAINT "training_phases_program_id_training_programs_id_fk" FOREIGN KEY ("program_id") REFERENCES "public"."training_programs"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "training_programs" ADD CONSTRAINT "training_programs_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "training_weeks" ADD CONSTRAINT "training_weeks_program_id_training_programs_id_fk" FOREIGN KEY ("program_id") REFERENCES "public"."training_programs"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "training_weeks" ADD CONSTRAINT "training_weeks_phase_id_training_phases_id_fk" FOREIGN KEY ("phase_id") REFERENCES "public"."training_phases"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_session_exercises" ADD CONSTRAINT "workout_session_exercises_session_id_workout_sessions_id_fk" FOREIGN KEY ("session_id") REFERENCES "public"."workout_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_session_exercises" ADD CONSTRAINT "workout_session_exercises_exercise_id_exercises_id_fk" FOREIGN KEY ("exercise_id") REFERENCES "public"."exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_session_exercises" ADD CONSTRAINT "workout_session_exercises_substituted_exercise_id_exercises_id_fk" FOREIGN KEY ("substituted_exercise_id") REFERENCES "public"."exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_athlete_id_athletes_id_fk" FOREIGN KEY ("athlete_id") REFERENCES "public"."athletes"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_scheduled_workout_id_scheduled_workouts_id_fk" FOREIGN KEY ("scheduled_workout_id") REFERENCES "public"."scheduled_workouts"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_program_id_training_programs_id_fk" FOREIGN KEY ("program_id") REFERENCES "public"."training_programs"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_sets" ADD CONSTRAINT "workout_sets_session_exercise_id_workout_session_exercises_id_fk" FOREIGN KEY ("session_exercise_id") REFERENCES "public"."workout_session_exercises"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_template_exercises" ADD CONSTRAINT "workout_template_exercises_template_id_workout_templates_id_fk" FOREIGN KEY ("template_id") REFERENCES "public"."workout_templates"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_template_exercises" ADD CONSTRAINT "workout_template_exercises_exercise_id_exercises_id_fk" FOREIGN KEY ("exercise_id") REFERENCES "public"."exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_template_exercises" ADD CONSTRAINT "workout_template_exercises_mobility_exercise_id_mobility_exercises_id_fk" FOREIGN KEY ("mobility_exercise_id") REFERENCES "public"."mobility_exercises"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "workout_templates" ADD CONSTRAINT "workout_templates_program_id_training_programs_id_fk" FOREIGN KEY ("program_id") REFERENCES "public"."training_programs"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "athlete_measurements_by_date" ON "athlete_measurements" USING btree ("athlete_id","measured_on");--> statement-breakpoint
CREATE INDEX "auth_sessions_by_user" ON "auth_sessions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "cardio_prescriptions_by_template" ON "cardio_prescriptions" USING btree ("template_id");--> statement-breakpoint
CREATE INDEX "cardio_sessions_by_date" ON "cardio_sessions" USING btree ("athlete_id","performed_on");--> statement-breakpoint
CREATE INDEX "cardio_sessions_by_scheduled" ON "cardio_sessions" USING btree ("scheduled_workout_id");--> statement-breakpoint
CREATE INDEX "exercises_by_name" ON "exercises" USING btree ("name");--> statement-breakpoint
CREATE INDEX "mobility_exercises_by_zone" ON "mobility_exercises" USING btree ("zone");--> statement-breakpoint
CREATE INDEX "personal_records_by_exercise" ON "personal_records" USING btree ("athlete_id","exercise_id");--> statement-breakpoint
CREATE INDEX "processed_mutations_by_user" ON "processed_mutations" USING btree ("user_id","created_at");--> statement-breakpoint
CREATE INDEX "recommendations_by_exercise" ON "progression_recommendations" USING btree ("athlete_id","exercise_id");--> statement-breakpoint
CREATE INDEX "scheduled_workouts_by_date" ON "scheduled_workouts" USING btree ("program_id","scheduled_date");--> statement-breakpoint
CREATE INDEX "soccer_sessions_by_date" ON "soccer_performance_sessions" USING btree ("athlete_id","performed_on");--> statement-breakpoint
CREATE INDEX "training_programs_by_athlete" ON "training_programs" USING btree ("athlete_id","status");--> statement-breakpoint
CREATE INDEX "session_exercises_by_session" ON "workout_session_exercises" USING btree ("session_id","sort_order");--> statement-breakpoint
CREATE INDEX "workout_sessions_by_date" ON "workout_sessions" USING btree ("athlete_id","performed_on");--> statement-breakpoint
CREATE INDEX "workout_sessions_by_scheduled" ON "workout_sessions" USING btree ("scheduled_workout_id","status");--> statement-breakpoint
CREATE INDEX "workout_sets_by_exercise" ON "workout_sets" USING btree ("session_exercise_id","set_number");--> statement-breakpoint
CREATE INDEX "template_exercises_by_template" ON "workout_template_exercises" USING btree ("template_id","sort_order");--> statement-breakpoint
CREATE INDEX "workout_templates_by_program" ON "workout_templates" USING btree ("program_id");