-- 작성: 2026-12-03 12:13 KST
-- Supabase MCP의 apply_migration으로 원격 프로젝트에 적용한 마이그레이션(create_shop_items)과 같은 내용이다.

-- 쇼핑 리스트 항목 테이블
create table public.shop_items (
  id bigint generated always as identity primary key,
  name text not null check (char_length(btrim(name)) between 1 and 200),
  done boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table public.shop_items is '쇼핑 리스트 항목 (로그인 없이 누구나 쓰는 공용 목록)';

-- RLS는 켜되, 지금은 로그인 없이 누구나 쓰도록 모두 허용한다
alter table public.shop_items enable row level security;

create policy "누구나 조회" on public.shop_items
  for select to anon, authenticated using (true);
create policy "누구나 추가" on public.shop_items
  for insert to anon, authenticated with check (true);
create policy "누구나 수정" on public.shop_items
  for update to anon, authenticated using (true) with check (true);
create policy "누구나 삭제" on public.shop_items
  for delete to anon, authenticated using (true);

-- 공개 키(anon)와 로그인 사용자(authenticated)가 읽고 쓸 수 있도록 권한을 준다
grant select, insert, update, delete on table public.shop_items to anon, authenticated;

-- 다른 창에서 바꾼 내용이 바로 보이도록 실시간 발행에 추가한다
alter publication supabase_realtime add table public.shop_items;
