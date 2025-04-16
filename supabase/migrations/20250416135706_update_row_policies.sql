create policy "Enable read access for all users"
on "public"."WorkoutType"
as permissive
for select
to public
using (true);



