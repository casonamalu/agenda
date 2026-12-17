-- A guide identifies one customer's commercial workflow and can be stored
-- on Venta, Prueba 1, Prueba 2 and Entrega for that customer.
-- Historical guide numbers in Venta are preserved.
create or replace function public.validate_appointment_sales_guide_number()
returns trigger
language plpgsql
set search_path to 'pg_catalog','public'
as $function$
begin
  new.sales_guide_number := nullif(btrim(new.sales_guide_number), '');

  if new.sales_guide_number is not null then
    if not exists (
      select 1 from public.appointment_types appointment_type
      where appointment_type.id = new.appointment_type_id
        and appointment_type.category::text in ('sale','trial','delivery')
    ) then
      raise exception 'El número de guía solo se puede registrar en Venta, Prueba o Entrega';
    end if;
    if exists (
      select 1 from public.appointments other
      where other.sales_guide_number = new.sales_guide_number
        and other.id <> new.id
        and other.client_id <> new.client_id
    ) then
      raise exception 'La guía % ya corresponde a otra clienta', new.sales_guide_number;
    end if;
  end if;

  return new;
end;
$function$;
