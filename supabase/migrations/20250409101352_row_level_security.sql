create policy "Enable insert for authenticated users only"
on "public"."Reps"
as permissive
for insert
to authenticated
with check (true);


create policy "Enable users to view their own data only"
on "public"."Reps"
as permissive
for select
to authenticated
using ((( SELECT auth.uid() AS uid) = "userId"));



