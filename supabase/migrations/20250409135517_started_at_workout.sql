alter table "public"."Reps" drop column "created_at";

alter table "public"."Reps" add column "endedAt" timestamp with time zone not null default now();

alter table "public"."Reps" add column "startedAt" timestamp with time zone;


