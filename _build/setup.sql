-- مطبخ دودو — إعداد قاعدة البيانات (Supabase)
-- شغّل الملف كله مرة واحدة من SQL Editor في مشروع qjtggzwqtrrsovzmjksr
-- بعد التنفيذ: قراءة المنيو للزوار فقط، والطلبات والأسعار والمخزون للمسؤول المسجل دخول فقط.

-- 1) عمود المخزون
alter table public.menu_items add column if not exists stock integer;
comment on column public.menu_items.stock is 'null = مش متتبع، 0 = خلص';

-- 2) تشغيل RLS
alter table public.menu_items  enable row level security;
alter table public.settings    enable row level security;
alter table public.orders      enable row level security;

-- 3) المنيو والإعدادات: قراءة عامة (المنيو بيقرأها كل زائر)
drop policy if exists menu_public_read   on public.menu_items;
create policy menu_public_read   on public.menu_items for select to anon, authenticated using (true);

drop policy if exists settings_public_read on public.settings;
create policy settings_public_read on public.settings for select to anon, authenticated using (true);

-- 4) التعديل على المنيو والإعدادات: للمسؤول فقط
drop policy if exists menu_admin_all   on public.menu_items;
create policy menu_admin_all   on public.menu_items for all to authenticated using (true) with check (true);

drop policy if exists settings_admin_all on public.settings;
create policy settings_admin_all on public.settings for all to authenticated using (true) with check (true);

-- 5) الطلبات: مفيش قراءة عامة خالص. الزائر بيحط طلب من الدالة بس.
drop policy if exists orders_anon_insert on public.orders;
drop policy if exists orders_admin_read  on public.orders;
drop policy if exists orders_admin_write on public.orders;
create policy orders_admin_read  on public.orders for select to authenticated using (true);
create policy orders_admin_write on public.orders for all    to authenticated using (true) with check (true);

-- 6) دالة إنشاء الطلب: بتحسب الإجمالي من جدول المنيو (مش من المتصفح)
--    وبتنقص المخزون، وبتخلي الصنف «غير متوفر» لما المخزون يخلص.
create or replace function public.place_order(
  p_name text, p_phone text, p_address text,
  p_items jsonb, p_notes text default null, p_source text default 'site'
) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid; v_total numeric := 0; v_item jsonb;
  v_price numeric; v_qty int; v_left int;
begin
  if p_name is null or length(trim(p_name)) = 0 then raise exception 'name required'; end if;
  if p_phone is null or p_phone !~ '^01[0-9]{9}$'      then raise exception 'phone invalid'; end if;
  if jsonb_array_length(p_items) = 0                   then raise exception 'empty order'; end if;

  -- الإجمالي من قاعدة البيانات
  for v_item in select * from jsonb_array_elements(p_items) loop
    v_qty := coalesce((v_item->>'qty')::int, 0);
    select price into v_price from public.menu_items where id = (v_item->>'id')::uuid;
    if v_price is null then raise exception 'unknown item %', v_item->>'id'; end if;
    if v_qty <= 0 then raise exception 'bad qty'; end if;
    v_total := v_total + v_price * v_qty;
  end loop;

  insert into public.orders (customer_name, customer_phone, customer_address, items, total, status, notes)
  values (p_name, p_phone, p_address, p_items, v_total, 'pending', p_notes)
  returning id into v_id;

  -- المخزون
  for v_item in select * from jsonb_array_elements(p_items) loop
    v_qty := (v_item->>'qty')::int;
    update public.menu_items
       set stock = stock - v_qty,
           is_available = case when (stock - v_qty) <= 0 then false else is_available end
     where id = (v_item->>'id')::uuid and stock is not null
     returning stock into v_left;
  end loop;

  return jsonb_build_object('order_id', v_id, 'total', v_total);
end $$;

revoke all on function public.place_order(text,text,text,jsonb,text,text) from public;
grant execute on function public.place_order(text,text,text,jsonb,text,text) to anon, authenticated;

-- 7) إصلاح صف «بطاطس» الكريب (معلّق لحد ما ميدو يقول السعر الصح)
-- update public.menu_items set category = 'الكريبات', price = 70, sort_order = 49
--  where id = '00000000-0000-4000-8000-000000000049';

-- ملاحظات مهمة بعد التنفيذ:
-- * admin.html القديم في المستودع هيبطّل يشوف الطلبات ويعدّل المنيو، لأن الكتابة والقراءة بقت للمسؤول المسجل بس.
-- * صفحة المنيو بتقرأ menu_items و settings كزائر: شغالة زي ما هي.
-- * أي تعديل أسعار أو مخزون من هنا ورايح يتعمل من لوحة المسؤول الجديدة.
